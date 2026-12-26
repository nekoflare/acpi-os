// rt_sigqueueinfo and rt_tgsigqueueinfo deliver the caller's siginfo, and a
// crash handler can re-raise SIGTRAP from int3 the way crashpad does: restore
// SIG_DFL, queue the signal with its original siginfo and return, so the
// process dies of SIGTRAP once the handler unblocks it.
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

static int failed;
static volatile int got_code, got_value;

#define CHECK(cond)                                                          \
    do {                                                                     \
        if (!(cond)) {                                                       \
            printf("FAIL line %d: %s (errno %d)\n", __LINE__, #cond, errno); \
            failed = 1;                                                      \
        }                                                                    \
    } while (0)

static void on_usr1(int sig, siginfo_t *si, void *uc)
{
    (void)sig;
    (void)uc;
    got_code = si->si_code;
    got_value = si->si_value.sival_int;
}

static void reraise(int sig, siginfo_t *si, void *uc)
{
    (void)uc;
    signal(sig, SIG_DFL);
    syscall(SYS_rt_tgsigqueueinfo, getpid(), syscall(SYS_gettid), sig, si);
}

int main(void)
{
    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_sigaction = on_usr1;
    sa.sa_flags = SA_SIGINFO;
    CHECK(sigaction(SIGUSR1, &sa, 0) == 0);

    siginfo_t si;
    memset(&si, 0, sizeof si);
    si.si_signo = SIGUSR1;
    si.si_code = SI_QUEUE;
    si.si_value.sival_int = 1234;
    CHECK(syscall(SYS_rt_tgsigqueueinfo, getpid(), syscall(SYS_gettid), SIGUSR1, &si) == 0);
    CHECK(got_code == SI_QUEUE && got_value == 1234);

    got_code = 0;
    si.si_value.sival_int = 99;
    CHECK(syscall(SYS_rt_sigqueueinfo, getpid(), SIGUSR1, &si) == 0);
    CHECK(got_code == SI_QUEUE && got_value == 99);

    errno = 0;
    CHECK(syscall(SYS_rt_tgsigqueueinfo, getpid(), 0x7ffffff0, SIGUSR1, &si) == -1 && errno == ESRCH);
    errno = 0;
    CHECK(syscall(SYS_rt_sigqueueinfo, getpid(), SIGUSR1, (void *)8) == -1 && errno == EFAULT);

    pid_t child = fork();
    if (!child) {
        // A process may not forge a positive si_code for another process.
        si.si_code = SI_USER;
        errno = 0;
        int r = syscall(SYS_rt_sigqueueinfo, getppid(), SIGUSR1, &si);
        if (r != -1 || errno != EPERM) _exit(2);

        memset(&sa, 0, sizeof sa);
        sa.sa_sigaction = reraise;
        sa.sa_flags = SA_SIGINFO;
        sigaction(SIGTRAP, &sa, 0);
        __asm__ volatile("int3");
        _exit(3); // The re-raised SIGTRAP never let us get here.
    }
    int status;
    CHECK(waitpid(child, &status, 0) == child);
    CHECK(WIFSIGNALED(status) && WTERMSIG(status) == SIGTRAP);
    if (!WIFSIGNALED(status)) printf("child status 0x%x\n", status);

    puts(failed ? "FAIL" : "PASS");
    return failed;
}
