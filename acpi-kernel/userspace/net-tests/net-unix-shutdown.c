// shutdown() on AF_UNIX socketpairs, as Chromium's sandbox host uses it:
// SHUT_WR gives the peer EOF after buffered data and POLLRDHUP, and later
// writes fail with EPIPE; SHUT_RD makes the peer's writes fail; seqpacket
// pairs behave the same; pipes and bad "how" values are rejected.
#include <errno.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

#ifndef POLLRDHUP
#define POLLRDHUP 0x2000
#endif

static int failed;

#define CHECK(cond)                                                          \
    do {                                                                     \
        if (!(cond)) {                                                       \
            printf("FAIL line %d: %s (errno %d)\n", __LINE__, #cond, errno); \
            failed = 1;                                                      \
        }                                                                    \
    } while (0)

static void pair_test(int type)
{
    int sv[2];
    char buf[16];
    CHECK(socketpair(AF_UNIX, type, 0, sv) == 0);
    CHECK(write(sv[0], "hi", 2) == 2);
    CHECK(shutdown(sv[0], SHUT_WR) == 0);

    struct pollfd p = { .fd = sv[1], .events = POLLIN | POLLRDHUP };
    CHECK(poll(&p, 1, 0) == 1);
    CHECK(p.revents & POLLIN);
    CHECK(p.revents & POLLRDHUP);

    CHECK(read(sv[1], buf, sizeof buf) == 2 && !memcmp(buf, "hi", 2));
    CHECK(read(sv[1], buf, sizeof buf) == 0); // EOF, not a block

    errno = 0;
    CHECK(write(sv[0], "x", 1) == -1 && errno == EPIPE);
    // The other direction still works.
    CHECK(write(sv[1], "ok", 2) == 2);
    CHECK(read(sv[0], buf, sizeof buf) == 2 && !memcmp(buf, "ok", 2));

    CHECK(shutdown(sv[0], SHUT_RD) == 0);
    errno = 0;
    CHECK(write(sv[1], "x", 1) == -1 && errno == EPIPE);
    CHECK(read(sv[0], buf, sizeof buf) == 0);

    errno = 0;
    CHECK(shutdown(sv[0], 3) == -1 && errno == EINVAL);
    close(sv[0]);
    close(sv[1]);
}

int main(void)
{
    signal(SIGPIPE, SIG_IGN);
    pair_test(SOCK_STREAM);
    pair_test(SOCK_SEQPACKET);

    int sv[2];
    CHECK(socketpair(AF_UNIX, SOCK_STREAM, 0, sv) == 0);
    CHECK(shutdown(sv[1], SHUT_RDWR) == 0);
    struct pollfd p = { .fd = sv[1], .events = POLLIN };
    CHECK(poll(&p, 1, 0) == 1 && (p.revents & POLLHUP));
    close(sv[0]);
    close(sv[1]);

    int fds[2];
    CHECK(pipe(fds) == 0);
    errno = 0;
    CHECK(shutdown(fds[0], SHUT_WR) == -1 && errno == ENOTSOCK);

    puts(failed ? "FAIL" : "PASS");
    return failed;
}
