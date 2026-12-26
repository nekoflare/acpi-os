// cmatrix under bash on a st-style terminal stream, ended with ^C and with q.
// After each, bash must print a prompt and run the next command with the
// terminal back in canonical mode with echo.
// disk: cmatrix ncurses
// disk-file: bin/bash=../../../target/acpi-kernel-bash/bash.elf
// timeout: 120
// expect: tty cmatrix done
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <termios.h>
#include <time.h>
#include <unistd.h>

#define TIOCMAKESTREAM 0x54F0

static int failed;
static int master;
static char out[1 << 20];
static size_t used;

#define CHECK(cond)                                                          \
    do {                                                                     \
        if (!(cond)) {                                                       \
            printf("FAIL line %d: %s (errno %d)\n", __LINE__, #cond, errno); \
            failed = 1;                                                      \
        }                                                                    \
    } while (0)

static long now_ms(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1000 + ts.tv_nsec / 1000000;
}

// Collect terminal output for ms milliseconds, or until text appears after
// offset from.
static int pump(int ms, size_t from, const char *text)
{
    long end = now_ms() + ms;
    for (;;) {
        if (text && used > from) {
            out[used] = 0;
            if (memmem(out + from, used - from, text, strlen(text))) return 1;
        }
        long left = end - now_ms();
        if (left <= 0) return 0;
        struct pollfd p = {master, POLLIN, 0};
        if (poll(&p, 1, left) <= 0) continue;
        ssize_t n = read(master, out + used, sizeof out - 1 - used);
        if (n > 0) used += n;
        if (n == 0) return 0;
    }
}

static void dump(const char *label, size_t from)
{
    size_t start = used > from + 600 ? used - 600 : from;
    printf("%s (%zu bytes, last %zu):\n", label, used - from, used - start);
    for (size_t i = start; i < used; i++) {
        unsigned char c = out[i];
        if (c == 27) fputs("\\e", stdout);
        else if (c == '\r') fputs("\\r", stdout);
        else if (c == '\n') fputs("\\n\n", stdout);
        else if (c < 32 || c > 126) printf("\\x%02x", c);
        else putchar(c);
    }
    putchar('\n');
}

static void show_procs(void)
{
    DIR *d = opendir("/proc");
    struct dirent *e;
    while (d && (e = readdir(d))) {
        if (e->d_name[0] < '1' || e->d_name[0] > '9') continue;
        char path[64], buf[512];
        snprintf(path, sizeof path, "/proc/%s/stat", e->d_name);
        int fd = open(path, O_RDONLY);
        if (fd < 0) continue;
        ssize_t n = read(fd, buf, sizeof buf - 1);
        close(fd);
        if (n > 0) {
            buf[n] = 0;
            char *cut = buf;
            for (int field = 0; *cut && field < 8; cut++) if (*cut == ' ') field++;
            *cut = 0;
            printf("  %s\n", buf);
        }
    }
    if (d) closedir(d);
}

static void show_termios(const char *label)
{
    struct termios t;
    CHECK(tcgetattr(master, &t) == 0);
    printf("%s: lflag=%#x iflag=%#x oflag=%#x\n", label, t.c_lflag, t.c_iflag, t.c_oflag);
}

static void round_trip(const char *how, const char *key)
{
    size_t from = used;
    CHECK(write(master, "cmatrix\n", 8) == 8);
    pump(3000, from, NULL);
    dump("cmatrix running", from);
    show_termios("termios in cmatrix");
    from = used;
    CHECK(write(master, key, 1) == 1);
    int prompt = pump(5000, from, "PROMPT>");
    dump(how, from);
    CHECK(prompt);
    if (!prompt) {
        show_procs();
        pump(2000, used, NULL);
        printf("2 s later, %zu more bytes\n", used - from);
        show_procs();
    }
    show_termios("termios at the prompt");
    from = used;
    CHECK(write(master, "echo still-alive\n", 17) == 17);
    CHECK(pump(5000, from, "still-alive\n"));
    dump("after echo", from);
}

int main(void)
{
    int pair[2];
    CHECK(socketpair(AF_UNIX, SOCK_STREAM, 0, pair) == 0);
    master = pair[0];
    CHECK(ioctl(master, TIOCMAKESTREAM, 0) == 0);
    struct winsize ws = {24, 80, 0, 0};
    CHECK(ioctl(master, TIOCSWINSZ, &ws) == 0);

    pid_t shell = fork();
    if (shell == 0) {
        close(master);
        setsid();
        dup2(pair[1], 0);
        dup2(pair[1], 1);
        dup2(pair[1], 2);
        ioctl(0, TIOCSCTTY, 0);
        close(pair[1]);
        setenv("TERM", "st-256color", 1);
        setenv("TERMINFO", "/usr/share/terminfo", 1);
        setenv("PS1", "PROMPT> ", 1);
        setenv("PATH", "/bin:/usr/bin", 1);
        setenv("HOME", "/", 1);
        execl("/bin/bash", "bash", "--norc", "--noprofile", "-i", (char *)0);
        _exit(127);
    }
    close(pair[1]);
    CHECK(pump(10000, 0, "PROMPT>"));
    dump("startup", 0);
    show_termios("termios at the first prompt");

    round_trip("after ^C", "\x03");
    round_trip("after q", "q");

    CHECK(write(master, "exit\n", 5) == 5);
    pump(3000, used, NULL);
    int status = 0;
    CHECK(waitpid(shell, &status, 0) == shell);
    printf("bash status %#x\n", status);
    puts("tty cmatrix done");
    if (failed) return 1;
    puts("PASS");
    return 0;
}
