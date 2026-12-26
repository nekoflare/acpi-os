// link: dynamic
// TEMP: several threads mmap/munmap stack-sized regions at once and check
// that no two live mappings overlap.
// timeout: 120
// expect: mmap overlap done
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <sys/mman.h>

#define N 4
#define ROUNDS 3000
#define SZ (132 * 1024)
static _Atomic(uintptr_t) live[N];
static atomic_int failed;

static void *worker(void *arg)
{
    long id = (long)arg;
    for (int i = 0; i < ROUNDS && !failed; i++) {
        unsigned char *m = mmap(0, SZ + (i % 3) * 4096, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
        if (m == MAP_FAILED) { printf("FAIL mmap\n"); failed = 1; break; }
        uintptr_t a = (uintptr_t)m;
        atomic_store(&live[id], a);
        for (int j = 0; j < N; j++) {
            uintptr_t b = atomic_load(&live[j]);
            if (j != id && b && b < a + SZ && a < b + SZ) {
                printf("FAIL overlap %lx %lx round %d\n", (unsigned long)a, (unsigned long)b, i);
                failed = 1;
            }
        }
        m[SZ - 1] = (unsigned char)id; m[0] = (unsigned char)id;
        if (m[SZ - 1] != id || m[0] != id) { printf("FAIL data\n"); failed = 1; }
        atomic_store(&live[id], 0);
        munmap(m, SZ + (i % 3) * 4096);
    }
    return 0;
}

int main(void)
{
    pthread_t t[N];
    for (long i = 0; i < N; i++) pthread_create(&t[i], 0, worker, (void *)i);
    for (int i = 0; i < N; i++) pthread_join(t[i], 0);
    printf("mmap overlap done\n");
    if (!failed) printf("PASS\n");
    return failed;
}
