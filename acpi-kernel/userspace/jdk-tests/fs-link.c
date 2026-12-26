// link/linkat give the new name a copy of the file (apk extracts tzdata's
// zoneinfo aliases as hard links), and fchdir enters an open directory.
// disk: musl-runtime
// disk-rw
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define BIG (3 * 1024 * 1024 + 123)

static int fails;

#define CHECK(c) do { if (!(c)) { printf("FAIL %s:%d: %s (errno %d)\n", \
    __FILE__, __LINE__, #c, errno); fails++; } } while (0)

static unsigned char pat(size_t i) { return (unsigned char)(i * 131 + (i >> 12)); }

static int same(const char *path, size_t len)
{
    int fd = open(path, O_RDONLY);
    if (fd < 0) return 0;
    unsigned char *b = malloc(len + 1);
    size_t got = 0;
    ssize_t n;
    while ((n = read(fd, b + got, len + 1 - got)) > 0) got += n;
    close(fd);
    int ok = got == len;
    for (size_t i = 0; ok && i < len; i++) ok = b[i] == pat(i);
    free(b);
    return ok;
}

int main(void)
{
    struct stat st;
    char buf[256];
    mkdir("/lt", 0755);
    int fd = open("/lt/a", O_CREAT | O_TRUNC | O_WRONLY, 0640);
    CHECK(fd >= 0);
    unsigned char *b = malloc(BIG);
    for (size_t i = 0; i < BIG; i++) b[i] = pat(i);
    CHECK(write(fd, b, BIG) == BIG);
    close(fd);
    free(b);
    sync(); // the source is read back through the disk, not only the cache

    CHECK(link("/lt/a", "/lt/b") == 0);
    CHECK(same("/lt/b", BIG));
    CHECK(stat("/lt/b", &st) == 0 && (st.st_mode & 07777) == 0640 && S_ISREG(st.st_mode));
    CHECK(link("/lt/a", "/lt/b") < 0 && errno == EEXIST);
    CHECK(link("/lt", "/lt/d") < 0 && errno == EPERM);
    CHECK(link("/lt/missing", "/lt/c") < 0 && errno == ENOENT);
    CHECK(linkat(AT_FDCWD, "/lt/a", AT_FDCWD, "/lt/c", 0x8000) < 0 && errno == EINVAL);

    fd = open("/lt/e", O_CREAT | O_WRONLY, 0600);
    CHECK(fd >= 0 && write(fd, "", 0) == 0);
    close(fd);
    CHECK(link("/lt/e", "/lt/e2") == 0 && stat("/lt/e2", &st) == 0 && st.st_size == 0);

    CHECK(symlink("a", "/lt/s") == 0);
    CHECK(linkat(AT_FDCWD, "/lt/s", AT_FDCWD, "/lt/s2", 0) == 0);
    CHECK(lstat("/lt/s2", &st) == 0 && S_ISLNK(st.st_mode));
    ssize_t n = readlink("/lt/s2", buf, sizeof buf);
    CHECK(n == 1 && buf[0] == 'a');
    CHECK(linkat(AT_FDCWD, "/lt/s", AT_FDCWD, "/lt/f", AT_SYMLINK_FOLLOW) == 0);
    CHECK(lstat("/lt/f", &st) == 0 && S_ISREG(st.st_mode) && same("/lt/f", BIG));

    int dfd = open("/lt", O_RDONLY | O_DIRECTORY);
    CHECK(dfd >= 0);
    CHECK(chdir("/") == 0);
    CHECK(fchdir(dfd) == 0);
    CHECK(getcwd(buf, sizeof buf) && strcmp(buf, "/lt") == 0);
    CHECK(link("a", "rel") == 0 && same("/lt/rel", BIG));
    CHECK(linkat(dfd, "a", dfd, "rel2", 0) == 0 && same("/lt/rel2", BIG));
    fd = open("/lt/a", O_RDONLY);
    CHECK(fchdir(fd) < 0 && errno == ENOTDIR);
    CHECK(linkat(fd, "", AT_FDCWD, "/lt/empty", AT_EMPTY_PATH) == 0 && same("/lt/empty", BIG));
    close(fd);
    CHECK(fchdir(999) < 0 && errno == EBADF);
    close(dfd);

    sync();
    CHECK(unlink("/lt/a") == 0);
    CHECK(same("/lt/b", BIG) && same("/lt/rel", BIG));

    if (fails) { printf("fs-link: %d failures\n", fails); return 1; }
    printf("PASS\n");
    return 0;
}
