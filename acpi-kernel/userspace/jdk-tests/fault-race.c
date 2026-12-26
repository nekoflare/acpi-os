// Page faults on lazy anonymous memory race mm changes from sibling threads
// (SMP_SCALING.md step 5b: UFFT resolves them without the scheduler lock,
// under the mm lock that munmap, mmap, madvise and mprotect also take).
// Faulting threads write and verify their own pages in a shared region while
// a mapper thread repeatedly maps, touches, frees and unmaps nearby regions
// and discards (MADV_DONTNEED) and reprotects pages of its own.
// timeout: 180
// expect: fault race done
#include <errno.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

#define PAGE 4096
#define FAULTERS 4
#define REGION_PAGES 2048 /* 8 MiB per round, shared by the faulters */
#define ROUNDS 12

static atomic_int failed;
static atomic_int stop;
static unsigned char *region;
static pthread_barrier_t start_round, end_round;

static void fail(const char *what, long detail)
{
    printf("FAIL %s %ld errno=%d\n", what, detail, errno);
    atomic_store(&failed, 1);
}

static void *faulter(void *arg)
{
    long id = (long)arg;
    for (int round = 0; round < ROUNDS; round++) {
        pthread_barrier_wait(&start_round);
        unsigned char tag = (unsigned char)(id * 37 + round + 1);
        // Interleave so neighbouring pages (one fault-around block) belong to
        // different threads.
        for (long p = id; p < REGION_PAGES; p += FAULTERS) {
            unsigned char *page = region + p * PAGE;
            if (page[100] != 0) fail("fresh page not zero", p);
            page[0] = tag;
            page[PAGE - 1] = tag;
        }
        for (long p = id; p < REGION_PAGES; p += FAULTERS) {
            unsigned char *page = region + p * PAGE;
            if (page[0] != tag || page[PAGE - 1] != tag) fail("page lost its data", p);
        }
        pthread_barrier_wait(&end_round);
    }
    return NULL;
}

static void *mapper(void *arg)
{
    (void)arg;
    long iterations = 0;
    while (!atomic_load(&stop)) {
        size_t len = (size_t)(16 + iterations % 48) * PAGE;
        unsigned char *m = mmap(NULL, len, PROT_READ | PROT_WRITE,
                                MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
        if (m == MAP_FAILED) { fail("mapper mmap", iterations); break; }
        for (size_t o = 0; o < len; o += PAGE) m[o] = 0x5A;
        if (madvise(m, len / 2, MADV_DONTNEED)) fail("madvise", iterations);
        if (m[0] != 0 || m[len - PAGE] != 0x5A) fail("madvise contents", iterations);
        if (mprotect(m + PAGE, PAGE, PROT_READ)) fail("mprotect", iterations);
        if (mprotect(m + PAGE, PAGE, PROT_READ | PROT_WRITE)) fail("mprotect back", iterations);
        m[PAGE] = 1;
        if (munmap(m, len)) fail("munmap", iterations);
        iterations++;
    }
    printf("mapper iterations=%ld\n", iterations);
    return NULL;
}

int main(void)
{
    pthread_t threads[FAULTERS], map_thread;
    pthread_barrier_init(&start_round, NULL, FAULTERS + 1);
    pthread_barrier_init(&end_round, NULL, FAULTERS + 1);
    for (long i = 0; i < FAULTERS; i++) pthread_create(&threads[i], NULL, faulter, (void *)i);
    pthread_create(&map_thread, NULL, mapper, NULL);
    for (int round = 0; round < ROUNDS; round++) {
        region = mmap(NULL, (size_t)REGION_PAGES * PAGE, PROT_READ | PROT_WRITE,
                      MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
        if (region == MAP_FAILED) { fail("region mmap", round); break; }
        pthread_barrier_wait(&start_round);
        pthread_barrier_wait(&end_round);
        // Unmap while the mapper is still busy; the next round maps again,
        // often at the same address.
        if (munmap(region, (size_t)REGION_PAGES * PAGE)) fail("region munmap", round);
    }
    atomic_store(&stop, 1);
    for (int i = 0; i < FAULTERS; i++) pthread_join(threads[i], NULL);
    pthread_join(map_thread, NULL);
    printf("fault race done\n");
    if (!atomic_load(&failed)) printf("PASS\n");
    return atomic_load(&failed);
}
