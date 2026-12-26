// LIVEPATCH.md §3 and §6: apply, stack and revert real patches on a
// LIVEPATCH=1 kernel with 4 CPUs, then apply and revert in a loop while a
// syscall-heavy load runs on every CPU.
//
// Each patch replaces aml.impl.SYPC (prctl) with 22 hand-written bytes:
//     cmp rcx, 0x4C50 ; jne 1f ; xor eax, eax ; mov edx, V ; ret
//  1: jmp SYPC+5
// so prctl(0x4C50) returns V and every other option falls through to the
// original body just past its 5-byte entry NOP. Unpatched, the option is
// unknown and prctl fails with ENOSYS.
// livepatch
// timeout: 120
// expect: livepatch: applied 'lp-one' (patch 1): 1 method, 22 bytes at 0x
// expect: livepatch:   aml.impl.SYPC 0x
// expect: livepatch: rejected 'lp-one': a newer applied patch replaces one of its methods (errno 16)
// expect: livepatch: reverted 'lp-two' (patch 2): 1 method, 22 bytes at 0x
// expect: livepatch: reverted 'lp-one' (patch 1)
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#define OPTION 0x4C50
#define CODE_SIZE 22
#define WORKERS 4

static int failures;

static void check(int ok, const char *what)
{
    if (!ok) {
        printf("FAIL %s\n", what);
        failures++;
    }
}

static char *slurp(const char *path)
{
    int fd = open(path, O_RDONLY);
    if (fd < 0)
        return NULL;
    size_t capacity = 1 << 16, used = 0;
    char *data = malloc(capacity + 1);
    for (;;) {
        if (used == capacity)
            data = realloc(data, (capacity *= 2) + 1);
        ssize_t n = read(fd, data + used, capacity - used);
        if (n <= 0)
            break;
        used += (size_t)n;
    }
    close(fd);
    data[used] = 0;
    return data;
}

static uint64_t kallsyms_lookup(const char *table, const char *name)
{
    size_t name_length = strlen(name);
    for (const char *line = table; *line;) {
        const char *end = strchr(line, '\n');
        if (!end)
            break;
        if ((size_t)(end - line) == 19 + name_length && !memcmp(line + 19, name, name_length))
            return strtoull(line, NULL, 16);
        line = end + 1;
    }
    return 0;
}

static uint8_t build_id[20];
static uint64_t arena_next, sypc;

static int read_status(void)
{
    char *text = slurp("/proc/livepatch");
    if (!text)
        return 0;
    const char *id = strstr(text, "build-id "), *next = strstr(text, "next ");
    int ok = id && next && sscanf(next, "next 0x%lx", &arena_next) == 1;
    for (int i = 0; ok && i < 20; ++i)
        ok = sscanf(id + 9 + 2 * i, "%2hhx", &build_id[i]) == 1;
    free(text);
    return ok;
}

/* A one-method blob replacing SYPC, loaded at Load, whose prctl(OPTION)
   returns Value. */
static void make_patch(uint8_t blob[88 + 16 + CODE_SIZE], const char *name, uint64_t load,
                       uint32_t value)
{
    memset(blob, 0, 88 + 16 + CODE_SIZE);
    memcpy(blob, "AMLPATCH", 8);
    uint32_t version = 1, count = 1;
    uint64_t code_size = CODE_SIZE;
    memcpy(blob + 8, &version, 4);
    memcpy(blob + 12, build_id, 20);
    strncpy((char *)blob + 32, name, 31);
    memcpy(blob + 64, &load, 8);
    memcpy(blob + 72, &code_size, 8);
    memcpy(blob + 80, &count, 4);
    memcpy(blob + 88, &sypc, 8);
    memcpy(blob + 96, &load, 8);
    uint8_t *code = blob + 104;
    static const uint8_t prefix[] = {
        0x48, 0x81, 0xf9, OPTION & 0xff, OPTION >> 8, 0, 0, // cmp rcx, OPTION
        0x75, 0x08,                                         // jne 1f
        0x31, 0xc0,                                         // xor eax, eax
        0xba,                                               // mov edx, imm32
    };
    memcpy(code, prefix, sizeof prefix);
    memcpy(code + 12, &value, 4);
    code[16] = 0xc3;                                        // ret
    code[17] = 0xe9;                                        // 1: jmp SYPC+5
    int32_t displacement = (int32_t)((sypc + 5) - (load + CODE_SIZE));
    memcpy(code + 18, &displacement, 4);
}

static int write_errno(const void *data, size_t length)
{
    int fd = open("/proc/livepatch", O_WRONLY);
    if (fd < 0)
        return -1000 - errno;
    ssize_t n = write(fd, data, length);
    int error = n < 0 ? errno : 0;
    close(fd);
    if (n >= 0 && (size_t)n != length)
        return -1;
    return error;
}

/* Apply a patch at the next free arena address. Returns the errno. */
static int apply(const char *name, uint32_t value)
{
    uint8_t blob[88 + 16 + CODE_SIZE];
    make_patch(blob, name, arena_next, value);
    int error = write_errno(blob, sizeof blob);
    if (!error)
        arena_next = (arena_next + CODE_SIZE + 63) & ~(uint64_t)63;
    return error;
}

static int revert(unsigned id)
{
    char command[32];
    int length = snprintf(command, sizeof command, "revert %u\n", id);
    return write_errno(command, (size_t)length);
}

/* prctl(OPTION): the patched value, or -errno. */
static long probe(void)
{
    long result = syscall(SYS_prctl, OPTION, 0, 0, 0, 0);
    return result < 0 ? -errno : result;
}

/* PR_GET_NO_NEW_PRIVS is 0: an option the patches pass to the old body. */
static int prctl_still_works(void)
{
    return syscall(SYS_prctl, 39, 0, 0, 0, 0) == 0;
}

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec / 1e9;
}

/* Hammer system calls, including the patched one, for Seconds. Exits with
   the number of wrong results, capped at 255. */
static void worker(double seconds)
{
    pid_t self = getpid();
    unsigned long calls = 0, patched = 0, bad = 0;
    double end = now() + seconds;
    while (now() < end) {
        for (int i = 0; i < 200; ++i) {
            long r = probe();
            if (r == 3)
                patched++;
            else if (r != -ENOSYS)
                bad++;
            if (getpid() != self)
                bad++;
            if (!prctl_still_works())
                bad++;
            calls += 3;
        }
    }
    printf("worker %d: %lu calls, %lu patched, %lu bad\n", self, calls, patched, bad);
    fflush(stdout);
    _exit(bad > 255 ? 255 : (int)bad);
}

int main(void)
{
    char *kallsyms = slurp("/proc/kallsyms");
    check(kallsyms != NULL, "/proc/kallsyms readable");
    if (!kallsyms)
        return 1;
    sypc = kallsyms_lookup(kallsyms, "aml.impl.SYPC");
    free(kallsyms);
    check(sypc && read_status(), "SYPC and status found");
    if (failures)
        return 1;
    printf("SYPC 0x%lx, arena next 0x%lx\n", sypc, arena_next);

    long r = probe();
    printf("unpatched prctl(0x%x) = %ld\n", OPTION, r);
    check(r == -ENOSYS, "unpatched option is unknown");

    // Apply, confirm, and see the patch in /proc.
    uint64_t one_load = arena_next;
    check(apply("lp-one", 1) == 0, "apply lp-one");
    r = probe();
    printf("after lp-one: %ld\n", r);
    check(r == 1, "lp-one changes the result");
    check(prctl_still_works(), "other prctl options reach the old body");
    char *status = slurp("/proc/livepatch");
    check(status && strstr(status, "patches 1\n") && strstr(status, "patch 1 lp-one applied") &&
              strstr(status, "methods=1\n") && strstr(status, " aml.impl.SYPC\n"),
          "status lists lp-one");
    printf("%s", status ? status : "");
    free(status);
    kallsyms = slurp("/proc/kallsyms");
    char line[96];
    snprintf(line, sizeof line, "%016lx t aml.impl.SYPC [lp-one]\n", one_load);
    check(kallsyms && strstr(kallsyms, line), "kallsyms lists the replacement");
    free(kallsyms);

    // A blob built for the old arena state is stale now.
    uint8_t stale[88 + 16 + CODE_SIZE];
    make_patch(stale, "lp-stale", one_load, 9);
    check(write_errno(stale, sizeof stale) == EADDRNOTAVAIL, "stale load address rejected");

    // Stack a second patch, then revert in order.
    check(apply("lp-two", 2) == 0, "apply lp-two");
    check(probe() == 2, "lp-two stacked on lp-one");
    check(revert(1) == EBUSY, "lp-one cannot be reverted under lp-two");
    check(probe() == 2, "failed revert changed nothing");
    check(revert(2) == 0, "revert lp-two");
    check(probe() == 1, "lp-one is back");
    check(revert(2) == EALREADY, "lp-two already reverted");
    check(revert(1) == 0, "revert lp-one");
    r = probe();
    printf("after both reverts: %ld\n", r);
    check(r == -ENOSYS, "original behaviour restored");
    check(prctl_still_works(), "other prctl options after revert");

    // Apply and revert in a loop under load on every CPU.
    pid_t workers[WORKERS];
    for (int i = 0; i < WORKERS; ++i) {
        workers[i] = fork();
        if (!workers[i])
            worker(4.0);
    }
    unsigned cycles = 0, id = 3, errors = 0;
    int running = WORKERS;
    while (running && cycles < 400) {
        if (apply("lp-loop", 3) || revert(id))
            errors++;
        ++id;
        ++cycles;
        for (int i = 0; i < WORKERS; ++i) {
            int code;
            if (workers[i] && waitpid(workers[i], &code, WNOHANG) == workers[i]) {
                check(WIFEXITED(code) && WEXITSTATUS(code) == 0, "worker saw only valid results");
                workers[i] = 0;
                --running;
            }
        }
    }
    for (int i = 0; i < WORKERS; ++i) {
        int code;
        if (workers[i] && waitpid(workers[i], &code, 0) == workers[i])
            check(WIFEXITED(code) && WEXITSTATUS(code) == 0, "worker saw only valid results");
    }
    printf("stress: %u apply/revert cycles, %u errors\n", cycles, errors);
    check(cycles >= 20 && !errors, "apply/revert loop under load");
    check(probe() == -ENOSYS, "unpatched after the loop");

    if (failures)
        return 1;
    printf("PASS\n");
    return 0;
}
