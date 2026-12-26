// FIONBIO, FIOCLEX and FIONCLEX on pipes, sockets and files. glycin (Firefox's
// image loader) spawns bwrap with Rust's Command::output(), which sets FIONBIO
// on both pipes and panics when the ioctl fails.
// expect: fionbio done
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <unistd.h>

static int failed;

#define CHECK(cond)                                                          \
    do {                                                                     \
        if (!(cond)) {                                                       \
            printf("FAIL line %d: %s (errno %d)\n", __LINE__, #cond, errno); \
            failed = 1;                                                      \
        }                                                                    \
    } while (0)

static void nonblock(int fd, int reader)
{
    int on = 1, off = 0;
    char c;
    CHECK(ioctl(fd, FIONBIO, &on) == 0);
    CHECK(fcntl(fd, F_GETFL) & O_NONBLOCK);
    if (reader) {
        errno = 0;
        CHECK(read(fd, &c, 1) == -1 && errno == EAGAIN);
    }
    CHECK(ioctl(fd, FIONBIO, &off) == 0);
    CHECK(!(fcntl(fd, F_GETFL) & O_NONBLOCK));
}

static void cloexec(int fd)
{
    CHECK(ioctl(fd, FIOCLEX) == 0);
    CHECK(fcntl(fd, F_GETFD) == FD_CLOEXEC);
    CHECK(ioctl(fd, FIONCLEX) == 0);
    CHECK(fcntl(fd, F_GETFD) == 0);
}

int main(void)
{
    int p[2], s[2], on = 1;
    CHECK(pipe(p) == 0);
    nonblock(p[0], 1);
    nonblock(p[1], 0);
    cloexec(p[0]);
    CHECK(socketpair(AF_UNIX, SOCK_STREAM, 0, s) == 0);
    nonblock(s[0], 1);
    cloexec(s[1]);

    int f = open("/bin/fionbio.elf", O_RDONLY);
    CHECK(f >= 0);
    CHECK(ioctl(f, FIONBIO, &on) == 0);
    cloexec(f);
    errno = 0;
    CHECK(ioctl(99, FIONBIO, &on) == -1 && errno == EBADF);
    CHECK(ioctl(p[0], FIONBIO, (void *)8) == -1 && errno == EFAULT);

    // Command::output(): read a child's stdout and stderr through
    // non-blocking pipes until both close.
    int out[2], err[2];
    CHECK(pipe(out) == 0 && pipe(err) == 0);
    pid_t pid = fork();
    if (pid == 0) {
        close(out[0]);
        close(err[0]);
        write(out[1], "out", 3);
        write(err[1], "err", 3);
        _exit(0);
    }
    close(out[1]);
    close(err[1]);
    CHECK(ioctl(out[0], FIONBIO, &on) == 0 && ioctl(err[0], FIONBIO, &on) == 0);
    char buf[16];
    size_t got = 0;
    int open_fds = 2, rd[2] = {out[0], err[0]};
    while (open_fds) {
        for (int i = 0; i < 2; i++) {
            if (rd[i] < 0) continue;
            ssize_t n = read(rd[i], buf + got, sizeof buf - got);
            if (n > 0) got += n;
            else if (n == 0) { close(rd[i]); rd[i] = -1; open_fds--; }
            else CHECK(errno == EAGAIN);
        }
        if (open_fds) usleep(1000);
    }
    CHECK(got == 6);
    int status;
    CHECK(waitpid(pid, &status, 0) == pid && WIFEXITED(status));

    printf("fionbio done\n");
    if (!failed) printf("PASS\n");
    return failed;
}
