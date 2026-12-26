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
   lists consistent for any that do not.

   The static arena serves boot until the memory map is known. When it and
   the free lists run out, the heap grows in chunks taken from the top of
   physical memory (acpi_heap_take in boot.c), so it is bounded by free RAM
   rather than by the arena. The unused tail of a full arena or chunk is
   split into free blocks before a new chunk replaces it. */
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

#define HEAP_CHUNK ((size_t)8 << 20)
#define HEAP_SPANS 1024

static _Alignas(max_align_t) unsigned char arena[HEAP_BYTES];
static size_t used;
static heap_block *free_lists[HEAP_CLASSES];
static uint32_t heap_lock;
/* Grown memory: the chunk being carved, and every chunk for free()'s check.
   Chunks from the frontier are usually adjacent, so spans merge. */
static unsigned char *chunk_next, *chunk_end;
static struct { uintptr_t base, end; } spans[HEAP_SPANS];
static unsigned span_count;

uint64_t acpi_heap_take(uint64_t bytes);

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

/* Split [Start, Start + Bytes) into free blocks, largest classes first.
   Heap lock held. */
static void heap_donate(unsigned char *start, size_t bytes)
{
    while (bytes >= ((size_t)1 << HEAP_MIN_SHIFT)) {
        unsigned size_class = HEAP_CLASSES - 1;
        while (((size_t)1 << (size_class + HEAP_MIN_SHIFT)) > bytes)
            --size_class;
        heap_block *block = (heap_block *)start;
        block->magic = 0;
        block->size_class = size_class;
        block->next_free = free_lists[size_class];
        free_lists[size_class] = block;
        size_t block_bytes = (size_t)1 << (size_class + HEAP_MIN_SHIFT);
        start += block_bytes;
        bytes -= block_bytes;
    }
}

/* Carve a block from the current chunk, growing by a new chunk when it is
   too small. Heap lock held. */
static heap_block *heap_grow(size_t block_bytes)
{
    if ((size_t)(chunk_end - chunk_next) < block_bytes) {
        size_t bytes = block_bytes > HEAP_CHUNK ? block_bytes : HEAP_CHUNK;
        uintptr_t base = span_count < HEAP_SPANS ? (uintptr_t)acpi_heap_take(bytes) : 0;
        if (!base)
            return NULL;
        if (used < sizeof(arena)) {
            heap_donate(arena + used, sizeof(arena) - used);
            used = sizeof(arena);
        }
        heap_donate(chunk_next, (size_t)(chunk_end - chunk_next));
        if (span_count && spans[span_count - 1].base == base + bytes)
            spans[span_count - 1].base = base;
        else
            spans[span_count++] = (__typeof__(spans[0])){base, base + bytes};
        chunk_next = (unsigned char *)base;
        chunk_end = chunk_next + bytes;
    }
    heap_block *block = (heap_block *)chunk_next;
    chunk_next += block_bytes;
    return block;
}

/* Heap lock held. */
static int heap_owns(const unsigned char *block)
{
    if (block >= arena && block < arena + used)
        return 1;
    for (unsigned i = 0; i < span_count; ++i)
        if ((uintptr_t)block >= spans[i].base && (uintptr_t)block < spans[i].end)
            return 1;
    return 0;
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
    } else {
        block = heap_grow(block_bytes);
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
    heap_acquire();
    if (!heap_owns((const unsigned char *)block) ||
        block->magic != HEAP_MAGIC || block->size_class >= HEAP_CLASSES) {
        heap_release();
        return; // Not ours, or already freed.
    }
    block->magic = 0;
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
