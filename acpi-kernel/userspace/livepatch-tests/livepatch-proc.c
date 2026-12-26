// LIVEPATCH.md §2: /proc/kallsyms and /proc/livepatch on a LIVEPATCH=1
// kernel. Reads both, then writes one malformed patch blob per rejection
// case and checks its errno, and that a rejected write changes nothing.
// livepatch
// expect: livepatch: rejected 'lp-test': build ID differs from the running kernel (errno 116)
// expect: livepatch: rejected: bad magic (errno 8)
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int failures;

static void check(int ok, const char *what)
{
    if (!ok) {
        printf("FAIL %s\n", what);
        failures++;
    }
}

static char *slurp(const char *path, size_t *length)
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
    *length = used;
    return data;
}

/* Address of "name" in /proc/kallsyms with the given type letter. */
static uint64_t kallsyms_lookup(const char *table, const char *name, char *type)
{
    size_t name_length = strlen(name);
    for (const char *line = table; *line;) {
        const char *end = strchr(line, '\n');
        if (!end)
            break;
        if ((size_t)(end - line) == 19 + name_length && !memcmp(line + 19, name, name_length)) {
            *type = line[17];
            return strtoull(line, NULL, 16);
        }
        line = end + 1;
    }
    return 0;
}

struct status {
    uint8_t build_id[20];
    uint64_t arena, next, free, patches;
};

static int read_status(struct status *status)
{
    size_t length;
    char *text = slurp("/proc/livepatch", &length);
    if (!text)
        return 0;
    const char *id = strstr(text, "build-id ");
    int ok = id && sscanf(strstr(text, "arena "), "arena 0x%lx", &status->arena) == 1 &&
             sscanf(strstr(text, "next "), "next 0x%lx", &status->next) == 1 &&
             sscanf(strstr(text, "free "), "free %lu", &status->free) == 1 &&
             sscanf(strstr(text, "patches "), "patches %lu", &status->patches) == 1;
    for (int i = 0; ok && i < 20; ++i)
        ok = sscanf(id + 9 + 2 * i, "%2hhx", &status->build_id[i]) == 1;
    if (ok)
        printf("status: %s", text);
    free(text);
    return ok;
}

/* A blob as LIVEPATCH.md describes it: 88-byte header, (old, new) pairs,
   then the image. */
struct blob {
    uint8_t *data;
    size_t length;
};

static struct blob make_blob(const struct status *status, const char *name, uint32_t count,
                             const uint64_t *old, const uint64_t *new, uint64_t code_size)
{
    struct blob blob;
    blob.length = 88 + 16 * (size_t)count + code_size;
    blob.data = calloc(1, blob.length);
    memcpy(blob.data, "AMLPATCH", 8);
    uint32_t version = 1;
    memcpy(blob.data + 8, &version, 4);
    memcpy(blob.data + 12, status->build_id, 20);
    strncpy((char *)blob.data + 32, name, 32);
    memcpy(blob.data + 64, &status->next, 8);
    memcpy(blob.data + 72, &code_size, 8);
    memcpy(blob.data + 80, &count, 4);
    for (uint32_t i = 0; i < count; ++i) {
        memcpy(blob.data + 88 + 16 * i, &old[i], 8);
        memcpy(blob.data + 88 + 16 * i + 8, &new[i], 8);
    }
    memset(blob.data + 88 + 16 * count, 0xcc, code_size); // int3
    return blob;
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

static void expect_errno(const char *what, const void *data, size_t length, int expected)
{
    int got = write_errno(data, length);
    printf("%-34s errno %d (want %d)\n", what, got, expected);
    check(got == expected, what);
}

int main(void)
{
    struct stat st;
    check(!stat("/proc/livepatch", &st) && (st.st_mode & 07777) == 0600 && S_ISREG(st.st_mode),
          "/proc/livepatch is a 0600 file");
    check(!stat("/proc/kallsyms", &st) && (st.st_mode & 07777) == 0400 && S_ISREG(st.st_mode),
          "/proc/kallsyms is a 0400 file");

    size_t length;
    char *kallsyms = slurp("/proc/kallsyms", &length);
    check(kallsyms && length > 10000, "/proc/kallsyms has content");
    if (!kallsyms)
        return 1;
    size_t lines = 0, impl = 0;
    for (const char *p = kallsyms; (p = strchr(p, '\n')); ++p)
        lines++;
    for (const char *p = kallsyms; (p = strstr(p, " W aml.impl.")); ++p)
        impl++;
    printf("kallsyms: %zu bytes, %zu symbols, %zu weak aml.impl\n", length, lines, impl);
    check(impl > 500, "weak aml.impl symbols listed");
    char type = 0;
    uint64_t syio = kallsyms_lookup(kallsyms, "aml.impl.SYIO", &type);
    check(syio && type == 'W', "aml.impl.SYIO is a weak text symbol");
    uint64_t sywr = kallsyms_lookup(kallsyms, "aml.impl.SYWR", &type);
    uint64_t kern = kallsyms_lookup(kallsyms, "aml_KERN", &type);
    check(sywr && kern && type == 'T', "aml.impl.SYWR and aml_KERN found");
    printf("SYIO 0x%lx SYWR 0x%lx KERN 0x%lx\n", syio, sywr, kern);

    struct status before;
    check(read_status(&before), "/proc/livepatch parses");
    check(before.patches == 0 && before.next == before.arena && before.free == 0x200000,
          "fresh arena");
    check(syio % 16 == 0 && before.next - syio < (1ull << 31), "entries aligned, arena in reach");

    uint64_t old[2] = {syio, sywr}, new[2] = {before.next, before.next + 16};
    struct blob good = make_blob(&before, "lp-test", 2, old, new, 64);

    expect_errno("short write", good.data, 40, EINVAL);
    struct blob b = make_blob(&before, "lp-test", 2, old, new, 64);
    b.data[0] = 'X';
    expect_errno("bad magic", b.data, b.length, ENOEXEC);
    b = make_blob(&before, "lp-test", 2, old, new, 64);
    b.data[8] = 2;
    expect_errno("version 2", b.data, b.length, EPROTO);
    b = make_blob(&before, "lp-test", 2, old, new, 64);
    b.data[84] = 1;
    expect_errno("nonzero flags", b.data, b.length, EPROTO);
    b = make_blob(&before, "", 2, old, new, 64);
    expect_errno("empty name", b.data, b.length, EBADMSG);
    b = make_blob(&before, "bad name", 2, old, new, 64);
    expect_errno("name with a space", b.data, b.length, EBADMSG);
    b = make_blob(&before, "lp-test", 2, old, new, 64);
    b.data[12] ^= 1;
    expect_errno("build ID", b.data, b.length, ESTALE);
    b = make_blob(&before, "lp-test", 0, old, new, 64);
    expect_errno("no methods", b.data, b.length, ERANGE);
    expect_errno("trailing byte", good.data, good.length - 1, EINVAL);
    struct status shifted = before;
    shifted.next += 64;
    uint64_t new_shifted[2] = {shifted.next, shifted.next};
    b = make_blob(&shifted, "lp-test", 2, old, new_shifted, 64);
    expect_errno("load address", b.data, b.length, EADDRNOTAVAIL);
    b = make_blob(&before, "lp-test", 2, old, new, before.free + 1);
    expect_errno("larger than the arena", b.data, b.length, ENOSPC);
    b = make_blob(&before, "lp-test", 2, old, new, 3 << 20);
    expect_errno("larger than any patch", b.data, b.length, E2BIG);
    uint64_t not_patchable[2] = {kern, sywr};
    b = make_blob(&before, "lp-test", 2, not_patchable, new, 64);
    expect_errno("old entry aml_KERN", b.data, b.length, ENOENT);
    uint64_t mid[2] = {syio + 5, sywr};
    b = make_blob(&before, "lp-test", 2, mid, new, 64);
    expect_errno("old entry mid-function", b.data, b.length, ENOENT);
    uint64_t twice[2] = {syio, syio};
    b = make_blob(&before, "lp-test", 2, twice, new, 64);
    expect_errno("old entry twice", b.data, b.length, ENOTUNIQ);
    uint64_t outside[2] = {before.next, before.next + 64};
    b = make_blob(&before, "lp-test", 2, old, outside, 64);
    expect_errno("new entry past the image", b.data, b.length, ENXIO);
    expect_errno("revert unknown", "revert 7\n", 9, ESRCH);
    expect_errno("revert garbage", "revert x", 8, EDOM);
    // The unmodified blob is valid; livepatch-apply.c applies real patches.

    struct status after;
    check(read_status(&after) && after.patches == 0 && after.next == before.next,
          "rejected writes left the arena untouched");
    if (failures)
        return 1;
    printf("PASS\n");
    return 0;
}
