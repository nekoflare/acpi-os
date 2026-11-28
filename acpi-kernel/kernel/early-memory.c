#include <stddef.h>
#include <stdint.h>


void *memset(void *destination, int byte, size_t count)
{
    unsigned char *out = destination;
    for (size_t i = 0; i < count; ++i)
        out[i] = (unsigned char)byte;
    return destination;
}

void *memcpy(void *restrict destination, const void *restrict source, size_t count)
{
    unsigned char *out = destination;
    const unsigned char *in = source;
    for (size_t i = 0; i < count; ++i)
        out[i] = in[i];
    return destination;
}

int memcmp(const void *left, const void *right, size_t count)
{
    const unsigned char *a = left;
    const unsigned char *b = right;
    for (size_t i = 0; i < count; ++i) {
        if (a[i] != b[i])
            return (int)a[i] - (int)b[i];
    }
    return 0;
}

void *memmove(void *destination, const void *source, size_t count)
{
    unsigned char *out = destination;
    const unsigned char *in = source;
    if ((uintptr_t)out < (uintptr_t)in) {
        for (size_t i = 0; i < count; ++i)
            out[i] = in[i];
    } else {
        while (count) {
            --count;
            out[count] = in[count];
        }
    }
    return destination;
}

/* Kernel heap for the AML runtime. Blocks come in power-of-two size classes
   (header included) carved from a static arena; free() pushes a block onto
   its class list for reuse. The runtime frees what its collector and method
   scopes drop, so long uptimes reuse the same memory instead of exhausting
   the arena. Callers normally hold the scheduler lock; a spinlock keeps the
   lists consistent for any that do not. */
#define HEAP_BYTES (16u * 1024u * 1024u)
#define HEAP_MIN_SHIFT 5 // 32-byte blocks: 16-byte header, 16 bytes of data
#define HEAP_CLASSES 26
#define HEAP_MAGIC 0x48454150u

typedef struct heap_block {
    uint32_t magic;
    uint32_t size_class;
    struct heap_block *next_free;
} heap_block;
_Static_assert(sizeof(heap_block) == 16, "heap header keeps 16-byte alignment");

static _Alignas(max_align_t) unsigned char arena[HEAP_BYTES];
static size_t used;
static heap_block *free_lists[HEAP_CLASSES];
static uint32_t heap_lock;

static void heap_acquire(void)
{
    while (__atomic_exchange_n(&heap_lock, 1, __ATOMIC_ACQUIRE))
        while (__atomic_load_n(&heap_lock, __ATOMIC_RELAXED))
            __asm__ volatile("pause");
}

static void heap_release(void)
{
    __atomic_store_n(&heap_lock, 0, __ATOMIC_RELEASE);
}

void *calloc(size_t count, size_t size)
{
    if (count && size > SIZE_MAX / count)
        return NULL;
    size_t bytes = count * size;
    if (bytes > HEAP_BYTES)
        return NULL;
    unsigned size_class = 0;
    while (((size_t)1 << (size_class + HEAP_MIN_SHIFT)) < bytes + sizeof(heap_block))
        ++size_class;
    if (size_class >= HEAP_CLASSES)
        return NULL;
    size_t block_bytes = (size_t)1 << (size_class + HEAP_MIN_SHIFT);

    heap_acquire();
    heap_block *block = free_lists[size_class];
    if (block) {
        free_lists[size_class] = block->next_free;
    } else if (block_bytes <= sizeof(arena) - used) {
        block = (heap_block *)(arena + used);
        used += block_bytes;
    }
    heap_release();
    if (!block)
        return NULL;
    block->magic = HEAP_MAGIC;
    block->size_class = size_class;
    block->next_free = NULL;
    return memset(block + 1, 0, block_bytes - sizeof(heap_block));
}

void free(void *allocation)
{
    if (!allocation)
        return;
    heap_block *block = (heap_block *)allocation - 1;
    if ((unsigned char *)block < arena || (unsigned char *)block >= arena + used ||
        block->magic != HEAP_MAGIC || block->size_class >= HEAP_CLASSES)
        return; // Not ours, or already freed.
    block->magic = 0;
    heap_acquire();
    block->next_free = free_lists[block->size_class];
    free_lists[block->size_class] = block;
    heap_release();
}

/* Region methods scope their temporaries: aml_reset_allocations frees what
   they allocated, so the arena itself needs no checkpoint. */
size_t acpi_arena_mark(void)
{
    return 0;
}

void acpi_arena_reset(size_t mark)
{
    (void)mark;
}
