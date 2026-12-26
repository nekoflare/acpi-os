// LIVEPATCH.md §4 and §6: patches built by the livepatch tool from edited
// ASL. scripts/livepatch-test-build.sh runs the tool on the host against
// this test's kernel and bundle (and checks the tool's refusals), leaving
// two stacked SYPC (prctl) patches on the test volume:
//   /lp/prctl-a.lp  prctl(0x4C50) returns 77
//   /lp/b.lp        named prctl-b, returns 78, linked after prctl-a
// Every other prctl option runs the recompiled method body, which calls
// back into the running kernel's methods and C code.
// livepatch
// disk-late: scripts/livepatch-test-build.sh
// timeout: 180
// expect: livepatch: applied 'prctl-a' (patch 1): 1 method,
// expect: livepatch: applied 'prctl-b' (patch 2): 1 method,
// expect: livepatch: reverted 'prctl-b' (patch 2)
// expect: livepatch: reverted 'prctl-a' (patch 1)
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/prctl.h>
#include <sys/syscall.h>
#include <unistd.h>

#define OPTION 0x4C50

static int failures;

static void check(int ok, const char *what)
{
    if (!ok) {
        printf("FAIL %s\n", what);
        failures++;
    }
}

static uint8_t *slurp(const char *path, size_t *length)
{
    int fd = open(path, O_RDONLY);
    if (fd < 0)
        return NULL;
    size_t capacity = 1 << 16, used = 0;
    uint8_t *data = malloc(capacity + 1);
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
    *length = used;
    return data;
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

static int revert(unsigned id)
{
    char command[32];
    int length = snprintf(command, sizeof command, "revert %u\n", id);
    return write_errno(command, (size_t)length);
}

static long probe(void)
{
    long result = syscall(SYS_prctl, OPTION, 0, 0, 0, 0);
    return result < 0 ? -errno : result;
}

/* Options the patch leaves alone, through the recompiled body: the process
   name (PR_GET_NAME copies it out with UCOP) and PR_GET_DUMPABLE. */
static int others_work(const char *name)
{
    char got[17] = {0};
    return prctl(PR_GET_NAME, got) == 0 && !strcmp(got, name) && prctl(PR_GET_DUMPABLE) == 1 &&
           syscall(SYS_prctl, 0x7777, 0, 0, 0, 0) == -1 && errno == ENOSYS;
}

int main(void)
{
    size_t a_length, b_length;
    uint8_t *a = slurp("/lp/prctl-a.lp", &a_length);
    uint8_t *b = slurp("/lp/b.lp", &b_length);
    check(a && b && a_length > 88 && b_length > 88, "patch files on the test volume");
    if (failures)
        return 1;
    char name[17] = {0};
    prctl(PR_GET_NAME, name);
    printf("process name '%s', patches %zu and %zu bytes\n", name, a_length, b_length);
    check(probe() == -ENOSYS, "unpatched option is unknown");
    check(others_work(name), "other options before patching");

    check(write_errno(a, a_length - 1) == EINVAL, "truncated patch rejected");
    check(write_errno(b, b_length) == EADDRNOTAVAIL, "patch linked for later rejected");
    check(probe() == -ENOSYS, "rejected patches changed nothing");

    check(write_errno(a, a_length) == 0, "apply prctl-a");
    long r = probe();
    printf("after prctl-a: %ld\n", r);
    check(r == 77, "prctl-a changes the result");
    check(others_work(name), "other options through the recompiled body");
    size_t length;
    char *status = (char *)slurp("/proc/livepatch", &length);
    printf("%s", status ? status : "");
    check(status && strstr(status, "patch 1 prctl-a applied") &&
              strstr(status, " aml.impl.SYPC\n"),
          "status lists prctl-a");
    free(status);

    check(write_errno(b, b_length) == 0, "apply prctl-b on top");
    check(probe() == 78, "prctl-b stacked on prctl-a");
    check(others_work(name), "other options through prctl-b");
    check(revert(1) == EBUSY, "prctl-a cannot be reverted under prctl-b");
    check(revert(2) == 0, "revert prctl-b");
    check(probe() == 77, "prctl-a is back");
    check(revert(1) == 0, "revert prctl-a");
    r = probe();
    printf("after both reverts: %ld\n", r);
    check(r == -ENOSYS, "original behaviour restored");
    check(others_work(name), "other options after revert");
    check(write_errno(a, a_length) == EADDRNOTAVAIL, "reapplying a used patch is stale");

    if (failures)
        return 1;
    printf("PASS\n");
    return 0;
}
