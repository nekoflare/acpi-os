// Per-task syscalls completed without the scheduler lock (SMP_SCALING.md
// step 7, SYUL): getpid, gettid, uid/gid getters, sched_yield and
// rt_sigprocmask, from several threads at once, plus the cases that must
// fall back to the locked path (errors, absent pages, unblocking a pending
// signal, which has to be delivered before sigprocmask returns).
// timeout: 120
// expect: fast syscall done
#include <errno.h>
#include <pthread.h>
#include <sched.h>
#include <signal.h>
#include <stdatomic.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/syscall.h>
#include <unistd.h>

#define THREADS 4
#define ITERS 20000

static atomic_int failed;
static volatile sig_atomic_t got_usr1;
static pid_t pid;

static void fail(const char *what, long detail)
{
    printf("FAIL %s %ld errno=%d\n", what, detail, errno);
    atomic_store(&failed, 1);
}

static long raw_mask(int how, const void *set, void *old)
{
    return syscall(SYS_rt_sigprocmask, how, set, old, 8);
}

static void *worker(void *arg)
{
    long id = (long)arg;
    pid_t tid = (pid_t)syscall(SYS_gettid);
    if (tid == pid) fail("thread tid equals pid", id);
    unsigned long base, cur, old, bit = 1UL << (SIGUSR2 - 1 + 0);
    if (raw_mask(SIG_SETMASK, NULL, &base)) fail("get mask", id);
    for (long i = 0; i < ITERS; i++) {
        if (getpid() != pid) fail("getpid", i);
        if ((pid_t)syscall(SYS_gettid) != tid) fail("gettid", i);
        if (getuid() != 0 || geteuid() != 0 || getgid() != 0) fail("ids", i);
        unsigned long set = bit << (id % 2);
        if (raw_mask(SIG_BLOCK, &set, &old) || old != base) fail("block", i);
        if (raw_mask(SIG_SETMASK, NULL, &cur) || cur != (base | set)) fail("blocked mask", i);
        if (raw_mask(SIG_UNBLOCK, &set, &old) || old != (base | set)) fail("unblock", i);
        if ((i & 255) == 0) sched_yield();
    }
    return NULL;
}

static void on_usr1(int sig) { (void)sig; got_usr1 = 1; }

int main(void)
{
    pid = getpid();
    pthread_t t[THREADS];
    for (long i = 0; i < THREADS; i++) pthread_create(&t[i], NULL, worker, (void *)i);
    for (int i = 0; i < THREADS; i++) pthread_join(t[i], NULL);

    // SIGKILL and SIGSTOP stay unblockable.
    unsigned long all = ~0UL, cur, old;
    if (raw_mask(SIG_SETMASK, &all, &old)) fail("block all", 0);
    if (raw_mask(SIG_SETMASK, NULL, &cur)) fail("read all", 0);
    if (cur & ((1UL << (SIGKILL - 1)) | (1UL << (SIGSTOP - 1)))) fail("kill/stop blocked", (long)cur);
    if (raw_mask(SIG_SETMASK, &old, NULL)) fail("restore", 0);

    // Errors go to the locked path and still fail properly.
    errno = 0;
    if (raw_mask(7, &all, NULL) != -1 || errno != EINVAL) fail("bad how", errno);
    errno = 0;
    if (syscall(SYS_rt_sigprocmask, SIG_BLOCK, &all, NULL, 4) != -1 || errno != EINVAL) fail("bad size", errno);
    errno = 0;
    if (raw_mask(SIG_BLOCK, (void *)8, NULL) != -1 || errno != EFAULT) fail("bad set", errno);
    errno = 0;
    if (raw_mask(SIG_BLOCK, NULL, (void *)8) != -1 || errno != EFAULT) fail("bad old", errno);
    errno = 0;
    if (raw_mask(SIG_BLOCK, &all, (void *)main) != -1 || errno != EFAULT) fail("old in text", errno);
    if (raw_mask(SIG_SETMASK, &old, NULL)) fail("restore 2", 0);

    // Old set into a page that is not present yet (lazy mmap).
    unsigned long *lazy = mmap(NULL, 4096, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (lazy == MAP_FAILED) fail("mmap", 0);
    else {
        if (raw_mask(SIG_SETMASK, NULL, lazy) || *lazy != old) fail("old into lazy page", (long)*lazy);
        munmap(lazy, 4096);
    }

    // Unblocking a pending signal delivers it before sigprocmask returns.
    signal(SIGUSR1, on_usr1);
    unsigned long u1 = 1UL << (SIGUSR1 - 1);
    for (int i = 0; i < 100; i++) {
        got_usr1 = 0;
        if (raw_mask(SIG_BLOCK, &u1, NULL)) fail("block usr1", i);
        kill(pid, SIGUSR1);
        if (got_usr1) fail("delivered while blocked", i);
        if (raw_mask(SIG_UNBLOCK, &u1, NULL)) fail("unblock usr1", i);
        if (!got_usr1) fail("not delivered at unblock", i);
    }

    printf("fast syscall done\n");
    if (!atomic_load(&failed)) printf("PASS\n");
    return atomic_load(&failed);
}
