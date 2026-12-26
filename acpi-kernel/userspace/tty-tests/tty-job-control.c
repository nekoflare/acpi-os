// Terminal job control: sessions, process groups, the controlling terminal
// of a st-style terminal stream, and the line discipline signals.
// expect: tty job control done
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <termios.h>
#include <unistd.h>

#define TIOCMAKESTREAM 0x54F0

static int failed;

#define CHECK(cond)                                                          \
    do {                                                                     \
        if (!(cond)) {                                                       \
            printf("FAIL line %d: %s (errno %d)\n", __LINE__, #cond, errno); \
            failed = 1;                                                      \
        }                                                                    \
    } while (0)

// In the session leader, a failure ends the process with its line number.
#define LEADER_CHECK(cond)                                                   \
    do {                                                                     \
        if (!(cond)) {                                                       \
            printf("FAIL line %d: %s (errno %d)\n", __LINE__, #cond, errno); \
            _exit(1);                                                        \
        }                                                                    \
    } while (0)

static char proc_state(pid_t pid)
{
    char path[64], buf[256];
    snprintf(path, sizeof path, "/proc/%d/stat", pid);
    int fd = open(path, O_RDONLY);
    if (fd < 0) return '?';
    ssize_t n = read(fd, buf, sizeof buf - 1);
    close(fd);
    if (n <= 0) return '?';
    buf[n] = 0;
    char *p = strrchr(buf, ')');
    return p && p[1] == ' ' ? p[2] : '?';
}

// A job that reads the terminal forever.
static void reader(void)
{
    char buf[64];
    for (;;) {
        if (read(0, buf, sizeof buf) < 0 && errno != EINTR) _exit(2);
    }
}

static pid_t spawn_job(int tty)
{
    pid_t pid = fork();
    if (pid == 0) {
        setpgid(0, 0);
        dup2(tty, 0);
        reader();
    }
    // Both sides set the group, as shells do, so neither order races.
    setpgid(pid, pid);
    return pid;
}

static void leader(int tty, int ready, int go)
{
    pid_t me = getpid();
    int status;
    char c;

    LEADER_CHECK(setsid() == me);
    LEADER_CHECK(getsid(0) == me && getpgrp() == me);
    LEADER_CHECK(ioctl(tty, TIOCSCTTY, 0) == 0);
    LEADER_CHECK(tcgetpgrp(tty) == me);
    pid_t sid = 0;
    LEADER_CHECK(ioctl(tty, TIOCGSID, &sid) == 0 && sid == me);
    LEADER_CHECK(setpgid(0, 0) < 0 && errno == EPERM); // A session leader

    // A foreground job stops on VSUSP and continues on SIGCONT.
    pid_t job = spawn_job(tty);
    LEADER_CHECK(getpgid(job) == job && getsid(job) == me);
    LEADER_CHECK(tcsetpgrp(tty, job) == 0 && tcgetpgrp(tty) == job);
    LEADER_CHECK(write(ready, "z", 1) == 1);
    LEADER_CHECK(waitpid(job, &status, WUNTRACED) == job);
    LEADER_CHECK(WIFSTOPPED(status) && WSTOPSIG(status) == SIGTSTP);
    LEADER_CHECK(proc_state(job) == 'T');
    LEADER_CHECK(waitpid(job, &status, WUNTRACED | WNOHANG) == 0); // Reported once
    LEADER_CHECK(kill(-job, SIGCONT) == 0);
    LEADER_CHECK(waitpid(job, &status, WCONTINUED) == job && WIFCONTINUED(status));
    LEADER_CHECK(proc_state(job) != 'T');

    // VINTR ends it; its interrupted read restarted after the stop.
    LEADER_CHECK(write(ready, "c", 1) == 1);
    LEADER_CHECK(waitpid(job, &status, 0) == job);
    LEADER_CHECK(WIFSIGNALED(status) && WTERMSIG(status) == SIGINT);
    LEADER_CHECK(read(go, &c, 1) == 1);

    // A background job that reads the terminal stops with SIGTTIN.
    LEADER_CHECK(tcsetpgrp(tty, me) == 0);
    job = spawn_job(tty);
    LEADER_CHECK(waitpid(job, &status, WUNTRACED) == job);
    LEADER_CHECK(WIFSTOPPED(status) && WSTOPSIG(status) == SIGTTIN);
    siginfo_t info;
    memset(&info, 0, sizeof info);
    LEADER_CHECK(waitid(P_PGID, job, &info, WSTOPPED | WNOHANG) == 0 && info.si_pid == 0);
    LEADER_CHECK(kill(job, SIGKILL) == 0);
    memset(&info, 0, sizeof info);
    LEADER_CHECK(waitid(P_PGID, job, &info, WEXITED) == 0);
    LEADER_CHECK(info.si_pid == job && info.si_code == CLD_KILLED && info.si_status == SIGKILL);

    // A stop sent with kill() reaches every member of a group, including
    // one blocked in a sleep.
    pid_t sleeper = fork();
    if (sleeper == 0) {
        setpgid(0, 0);
        for (;;) sleep(1000);
    }
    setpgid(sleeper, sleeper);
    job = sleeper;
    pid_t second = fork();
    if (second == 0) {
        setpgid(0, job);
        for (;;) sleep(1000);
    }
    setpgid(second, job);
    LEADER_CHECK(kill(-job, SIGSTOP) == 0);
    LEADER_CHECK(waitpid(-job, &status, WUNTRACED) > 0 && WSTOPSIG(status) == SIGSTOP);
    LEADER_CHECK(waitpid(-job, &status, WUNTRACED) > 0 && WSTOPSIG(status) == SIGSTOP);
    LEADER_CHECK(kill(-job, SIGKILL) == 0);
    LEADER_CHECK(waitpid(-job, &status, 0) > 0 && WTERMSIG(status) == SIGKILL);
    LEADER_CHECK(waitpid(-job, &status, 0) > 0 && WTERMSIG(status) == SIGKILL);
    LEADER_CHECK(kill(-job, 0) < 0 && errno == ESRCH);
    _exit(0);
}

int main(void)
{
    pid_t me = getpid();
    int pair[2], ready[2], go[2], status;
    char c;

    CHECK(getpgrp() == me && getsid(0) == me);
    CHECK(setsid() < 0 && errno == EPERM); // Already a group leader
    CHECK(kill(0, 0) == 0);
    CHECK(kill(-0x7000, 0) < 0 && errno == ESRCH);
    CHECK(socketpair(AF_UNIX, SOCK_STREAM, 0, pair) == 0);
    CHECK(ioctl(pair[0], TIOCMAKESTREAM, 0) == 0);
    CHECK(pipe(ready) == 0 && pipe(go) == 0);
    // Not the caller's controlling terminal.
    pid_t pg;
    CHECK(ioctl(pair[1], TIOCGPGRP, &pg) < 0 && errno == ENOTTY);

    pid_t lead = fork();
    if (lead == 0) {
        close(pair[0]);
        leader(pair[1], ready[1], go[0]);
    }
    CHECK(lead > 0);

    // The terminal emulator's side: VSUSP, then text and VINTR.
    CHECK(read(ready[0], &c, 1) == 1 && c == 'z');
    CHECK(write(pair[0], "\x1a", 1) == 1);
    CHECK(read(ready[0], &c, 1) == 1 && c == 'c');
    CHECK(write(pair[0], "ab\x03", 3) == 2); // Text before the signal character
    CHECK(write(pair[0], "\x03", 1) == 1);
    CHECK(write(go[1], "g", 1) == 1);

    CHECK(waitpid(lead, &status, 0) == lead);
    CHECK(WIFEXITED(status) && WEXITSTATUS(status) == 0);

    // Closing the master hangs up the session.
    close(pair[0]);
    close(pair[1]);
    puts("tty job control done");
    if (failed) return 1;
    puts("PASS");
    return 0;
}
