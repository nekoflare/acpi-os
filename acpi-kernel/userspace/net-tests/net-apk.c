// Alpine's apk (recipes/apk-tools) against Alpine's real v3.25 repositories
// over HTTPS, with / as its root as on the desktop. Creates the database,
// installs tree (which pulls Alpine's musl and so replaces the volume's
// /lib/ld-musl-x86_64.so.1), runs it, installs tzdata (whose zoneinfo aliases
// are hard links in the package), and removes tree again. Needs Internet
// access through QEMU user networking. The desktop runs apk through
// config/apk-wrapper, which also keeps packages that replaced base files.
// net
// disk: musl-runtime zlib zlib-shared openssl ca-certificates apk-tools
// disk-dir: etc/apk=config/apk
// disk-rw
// timeout: 300
// expect: apk-tools 3.0.12, compiled for x86_64.
// expect: initdb ok
// expect: add tree ok
// expect: tree v2.
// expect: add tzdata ok
// expect: del tree ok
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

static char output[1 << 16];

// Runs a program and collects its standard output and error in output.
// Returns the exit status.
static int run(char *const arguments[])
{
    int out[2];
    if (pipe(out)) { return -1; }
    fflush(stdout);
    pid_t child = fork();
    if (child == 0) {
        dup2(out[1], 1);
        dup2(out[1], 2);
        close(out[0]);
        close(out[1]);
        char *const environment[] = {"HOME=/tmp", "PATH=/usr/bin:/bin:/usr/sbin:/sbin", NULL};
        execve(arguments[0], arguments, environment);
        dprintf(2, "FAIL exec %s errno=%d\n", arguments[0], errno);
        _exit(127);
    }
    close(out[1]);
    size_t length = 0;
    for (;;) {
        ssize_t n = read(out[0], output + length, sizeof output - 1 - length);
        if (n <= 0) { break; }
        length += (size_t)n;
    }
    output[length] = 0;
    close(out[0]);
    int status;
    if (waitpid(child, &status, 0) != child) { return -1; }
    return WIFEXITED(status) ? WEXITSTATUS(status) : 128 + WTERMSIG(status);
}

static ssize_t slurp(const char *path, char *buffer, size_t size)
{
    int fd = open(path, O_RDONLY);
    if (fd < 0) { return -1; }
    ssize_t n = read(fd, buffer, size);
    close(fd);
    return n;
}

static int step(const char *label, char *const arguments[])
{
    int status = run(arguments);
    fputs(output, stdout);
    if (status) {
        printf("FAIL %s status=%d\n", label, status);
        return 1;
    }
    printf("%s ok\n", label);
    return 0;
}

int main(void)
{
    char *const version[] = {"/usr/bin/apk", "--version", NULL};
    char *const initdb[] = {"/usr/bin/apk", "--initdb", "add", NULL};
    char *const add[] = {"/usr/bin/apk", "--no-progress", "add", "tree", NULL};
    char *const tree[] = {"/usr/bin/tree", "--version", NULL};
    char *const del[] = {"/usr/bin/apk", "--no-progress", "del", "tree", NULL};
    if (step("version", version) || step("initdb", initdb) || step("add tree", add) ||
        step("run tree", tree)) {
        return 1;
    }
    char *const tzdata[] = {"/usr/bin/apk", "--no-progress", "add", "tzdata", NULL};
    if (step("add tzdata", tzdata)) {
        return 1;
    }
    static char alias[1 << 14], zone[1 << 14];
    ssize_t na = slurp("/usr/share/zoneinfo/Poland", alias, sizeof alias);
    ssize_t nz = slurp("/usr/share/zoneinfo/Europe/Warsaw", zone, sizeof zone);
    if (na <= 0 || na != nz || memcmp(alias, zone, (size_t)na)) {
        printf("FAIL zoneinfo/Poland differs from Europe/Warsaw (%zd, %zd)\n", na, nz);
        return 1;
    }
    if (step("del tree", del)) {
        return 1;
    }
    if (access("/usr/bin/tree", F_OK) == 0) {
        printf("FAIL /usr/bin/tree still exists\n");
        return 1;
    }
    printf("PASS\n");
    return 0;
}
