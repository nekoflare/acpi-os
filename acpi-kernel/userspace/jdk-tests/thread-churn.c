// link: dynamic
// Threads created and joined in a tight loop from several creators at once.
// A new thread runs and exits while its creator is still finishing
// pthread_create (linking it into musl's thread list under the list lock),
// so it exercises clone, the thread-list futex and CLONE_CHILD_CLEARTID
// with syscalls completing on other CPUs (SMP_SCALING.md step 7).
// timeout: 120
// expect: thread churn done
#include <pthread.h>
#include <signal.h>
#include <stdatomic.h>
#include <stdio.h>

#define CREATORS 4
#define ROUNDS 1500

static atomic_int failed;
static __thread int tls_value = 7;

static void *child(void *arg)
{
    sigset_t set;
    sigemptyset(&set);
    sigaddset(&set, SIGUSR1);
    pthread_sigmask(SIG_BLOCK, &set, NULL);
    pthread_sigmask(SIG_UNBLOCK, &set, NULL);
    return tls_value == 7 ? arg : NULL;
}

static void *creator(void *arg)
{
    long id = (long)arg;
    for (long i = 0; i < ROUNDS; i++) {
        pthread_t t;
        void *result;
        if (pthread_create(&t, NULL, child, (void *)(i + 1))) {
            printf("FAIL create %ld/%ld\n", id, i);
            atomic_store(&failed, 1);
            break;
        }
        if (pthread_join(t, &result) || result != (void *)(i + 1)) {
            printf("FAIL join %ld/%ld\n", id, i);
            atomic_store(&failed, 1);
            break;
        }
    }
    return NULL;
}

int main(void)
{
    pthread_t t[CREATORS];
    for (long i = 0; i < CREATORS; i++) pthread_create(&t[i], NULL, creator, (void *)i);
    for (int i = 0; i < CREATORS; i++) pthread_join(t[i], NULL);
    printf("thread churn done\n");
    if (!atomic_load(&failed)) printf("PASS\n");
    return atomic_load(&failed);
}
