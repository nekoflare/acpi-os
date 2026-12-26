#include "../../src/runtime.h"
#include <stddef.h>

#define REQUEST(section_name) __attribute__((used, section(section_name)))
#define LIMINE_ID(a, b) {0xc7b1dd30df4c8b88, 0x0a82e883a194f07b, a, b}

/* Limine Boot Protocol request markers and base revision tag. */
REQUEST(".limine_requests_start")
static volatile uint64_t requests_start[] = {
    0xf6b8f4b39de7d1ae, 0xfab91a6940fcb9cf, 0x785c6ed015d3e316, 0x181e920a7852b9d9
};
REQUEST(".limine_requests")
static volatile uint64_t base_revision[] = {
    0xf9562b2d5c95a6c8, 0x6a7b384944536bdc, 6
};

struct rsdp_response {
    uint64_t revision;
    const void *address;
};

struct hhdm_response {
    uint64_t revision, offset;
};

struct memory_map_entry {
    uint64_t base, length, type;
};

struct memory_map_response {
    uint64_t revision, count;
    const struct memory_map_entry *const *entries;
};

/* Limine MP (SMP) boot protocol. Keep the field order in sync with Limine. */
struct limine_mp_info;
typedef void (*limine_goto_address)(struct limine_mp_info *);
struct limine_mp_info {
    uint32_t processor_id;
    uint32_t lapic_id;
    uint64_t reserved;
    limine_goto_address goto_address;
    uint64_t extra_argument;
};
struct limine_mp_response {
    uint64_t revision;
    uint32_t flags;
    uint32_t bsp_lapic_id;
    uint64_t cpu_count;
    struct limine_mp_info **cpus;
};

REQUEST(".limine_requests")
static volatile struct {
    uint64_t id[4], revision;
    const struct rsdp_response *response;
} rsdp_request = { .id = LIMINE_ID(0xc5e77b6b397e7b43, 0x27637845accdcf3c) };

REQUEST(".limine_requests")
static volatile struct {
    uint64_t id[4], revision;
    const struct hhdm_response *response;
} hhdm_request = { .id = LIMINE_ID(0x48dcf1cb8ad2b852, 0x63984e959a98244b) };

REQUEST(".limine_requests")
static volatile struct {
    uint64_t id[4], revision;
    const struct memory_map_response *response;
} memory_map_request = { .id = LIMINE_ID(0x67cf3d9d378a806f, 0xe304acdfc50c3c62) };

REQUEST(".limine_requests")
static volatile struct {
    uint64_t id[4], revision;
    const struct limine_mp_response *response;
    uint64_t flags;
} mp_request = { .id = LIMINE_ID(0x95a67b819a1b857e, 0xa0b61b723b6a73e0) };

#define ACPI_MAX_CPUS 64
#define ACPI_IDT_BYTES (256 * 16)
#define ACPI_GDT_ENTRIES 7
#define ACPI_TSS_BYTES 104

/* The first eight qwords are the ABI consumed by x86.S using %gs offsets. */
struct acpi_cpu_local {
    uint64_t scheduler_stack;
    uint64_t user_kernel_stack;
    uint64_t user_rsp;
    uint64_t kernel_cr3;
    uint64_t user_fx_state;
    uint64_t tss;
    struct acpi_cpu_local *self;
    volatile uint8_t irq_pending;
    uint8_t padding[7];
    uint64_t last_fault_vector;
    uint64_t last_fault_error;
    uint64_t last_fault_rip;
    /* Private root of the user task running on this CPU, or zero. */
    volatile uint64_t user_cr3;
    /* TLB shootdown IPIs this CPU has handled. */
    volatile uint64_t tlb_flushes;
    uint32_t lapic_id;
    uint32_t index;
    struct limine_mp_info *info;
    uint64_t gdt[ACPI_GDT_ENTRIES];
    uint8_t gdtr[10];
    uint8_t idt[ACPI_IDT_BYTES];
    uint8_t idtr[10];
    _Alignas(16) uint8_t private_tss[ACPI_TSS_BYTES];
    /* This CPU's AML execution state over the shared kernel namespace. */
    aml_context *aml;
    /* Bit N set while this CPU holds subsystem lock N. */
    uint32_t held_locks;
};

_Static_assert(offsetof(struct acpi_cpu_local, scheduler_stack) == 0, "GS ABI");
_Static_assert(offsetof(struct acpi_cpu_local, user_kernel_stack) == 8, "GS ABI");
_Static_assert(offsetof(struct acpi_cpu_local, user_rsp) == 16, "GS ABI");
_Static_assert(offsetof(struct acpi_cpu_local, kernel_cr3) == 24, "GS ABI");
_Static_assert(offsetof(struct acpi_cpu_local, user_fx_state) == 32, "GS ABI");
_Static_assert(offsetof(struct acpi_cpu_local, tss) == 40, "GS ABI");
_Static_assert(offsetof(struct acpi_cpu_local, self) == 48, "GS ABI");
_Static_assert(offsetof(struct acpi_cpu_local, irq_pending) == 56, "GS ABI");
_Static_assert(offsetof(struct acpi_cpu_local, user_cr3) == 88, "GS ABI");

static struct acpi_cpu_local cpu_locals[ACPI_MAX_CPUS];
static uint64_t cpu_count = 1;
static volatile uint64_t secondary_cpus_online;
// A test-and-set lock, not a ticket lock. The host can deschedule any vCPU.
// A ticket lock hands the lock to the next ticket in order, so when that
// waiter's vCPU is not running every other CPU spins until the host runs it
// again; a profile showed all six vCPUs stuck this way for 60-100 ms every
// few seconds. Here whichever waiter is running takes the lock, as Linux
// does in guests without paravirtual spinlocks (virt_spin_lock).
static uint32_t scheduler_locked;
/* Diagnostic snapshot for a scheduler-lock stall. The fields are published
   before the lock becomes visible as held and cleared just before release. */
static volatile uint32_t scheduler_owner_cpu = UINT32_MAX;
static volatile uint64_t scheduler_owner_site;
static volatile uint64_t scheduler_owner_since;
static uint64_t scheduler_diag_next_tsc;
// Bumped under the lock whenever a kernel mapping is removed or replaced.
// Each CPU flushes its TLB on acquire only when this has moved since it
// last flushed, instead of on every acquire.
static uint64_t kernel_mapping_generation;
static uint64_t cpu_mapping_generation[ACPI_MAX_CPUS];
static volatile uint32_t smp_release;
static volatile uint64_t scheduler_timer_ticks;
static volatile uint64_t scheduler_lapic_virtual;
static volatile uint32_t scheduler_x2apic;
static uint64_t syscall_entry_address;
static aml_context *kernel_context;

extern void acpi_load_gdt(const void *gdtr, uint64_t code, uint64_t data);
extern void acpi_load_cpu_tables(const void *gdt, const void *idt,
                                 uint64_t tss_selector, void *local);
extern void acpi_enable_cpu_features(void);
extern int32_t aml_SSTP(aml_context *, uint64_t *);

static _Noreturn void acpi_secondary_cpu(struct limine_mp_info *cpu);

static struct acpi_cpu_local *current_cpu(void)
{
    struct acpi_cpu_local *local;
    __asm__ volatile("movq %%gs:48, %0" : "=r"(local));
    return local;
}

// TEMP lock profile: held cycles, acquisitions, spin cycles, longest hold,
// CR3 reload cycles. Updated only while the lock is held, except spin.
static uint64_t lock_profile[5];
static uint64_t lock_held_since;
static uint64_t lock_spin_total;

static uint32_t console_busy;
static void console_out(uint8_t byte);
static inline uint64_t profile_tsc(void);

static void scheduler_diag_hex(uint64_t value)
{
    static const char digits[] = "0123456789abcdef";
    for (int shift = 60; shift >= 0; shift -= 4)
        console_out((uint8_t)digits[(value >> shift) & 15]);
}

/* Called from the spin loop, so this must never wait for the serial port or
   for another diagnostic writer. The regular console drainer shares this
   flag; if it is busy, a later waiter can still report the stall. */
/* Set to 1 to print SCHEDLOCK lines for lock waits over 10^9 cycles. */
#define SCHEDULER_STALL_REPORTS 0

static void scheduler_report_stall(uint64_t wait_cycles, uint64_t site)
{
    if (!SCHEDULER_STALL_REPORTS)
        return;
    /* Wait for a sustained stall before adding serial I/O to the contention. */
    if (wait_cycles < 1000000000)
        return;
    if (__atomic_exchange_n(&console_busy, 1, __ATOMIC_ACQUIRE))
        return;
    uint64_t now = profile_tsc();
    uint64_t next = __atomic_load_n(&scheduler_diag_next_tsc, __ATOMIC_RELAXED);
    if (now < next ||
        !__atomic_compare_exchange_n(&scheduler_diag_next_tsc, &next,
                                     now + 2000000000, 0,
                                     __ATOMIC_RELAXED, __ATOMIC_RELAXED)) {
        __atomic_store_n(&console_busy, 0, __ATOMIC_RELEASE);
        return;
    }

    struct acpi_cpu_local *local = current_cpu();
    uint64_t waiter = local ? local->index : UINT32_MAX;
    uint32_t owner = __atomic_load_n(&scheduler_owner_cpu, __ATOMIC_ACQUIRE);
    uint64_t owner_site = __atomic_load_n(&scheduler_owner_site, __ATOMIC_RELAXED);
    uint64_t owner_since = __atomic_load_n(&scheduler_owner_since, __ATOMIC_RELAXED);
    const char prefix[] = "SCHEDLOCK waiter=0x";
    for (unsigned i = 0; i < sizeof(prefix) - 1; ++i) console_out(prefix[i]);
    scheduler_diag_hex(waiter);
    const char owner_text[] = " owner=0x";
    for (unsigned i = 0; i < sizeof(owner_text) - 1; ++i) console_out(owner_text[i]);
    scheduler_diag_hex(owner);
    const char site_text[] = " site=0x";
    for (unsigned i = 0; i < sizeof(site_text) - 1; ++i) console_out(site_text[i]);
    scheduler_diag_hex(owner_site);
    const char waiter_site_text[] = " waiter_site=0x";
    for (unsigned i = 0; i < sizeof(waiter_site_text) - 1; ++i) console_out(waiter_site_text[i]);
    scheduler_diag_hex(site);
    const char wait_text[] = " wait_tsc=0x";
    for (unsigned i = 0; i < sizeof(wait_text) - 1; ++i) console_out(wait_text[i]);
    scheduler_diag_hex(wait_cycles);
    const char held_text[] = " held_tsc=0x";
    for (unsigned i = 0; i < sizeof(held_text) - 1; ++i) console_out(held_text[i]);
    scheduler_diag_hex(now - owner_since);
    console_out('\r');
    console_out('\n');
    __atomic_store_n(&console_busy, 0, __ATOMIC_RELEASE);
}

static inline uint64_t profile_tsc(void)
{
    uint32_t lo, hi;
    __asm__ volatile("rdtsc" : "=a"(lo), "=d"(hi));
    return ((uint64_t)hi << 32) | lo;
}

/* Livepatch rendezvous (LIVEPATCH.md section 3). The CPU that holds the
   scheduler lock brings every other online CPU here with interrupts off,
   changes kernel text, then releases them. Each one executes CPUID before
   it leaves, so it refetches the changed bytes.

   A CPU answers from the IPI handler when its interrupts are on (user mode,
   or idle in acpi_wait_irq), or else by polling: every path that runs with
   interrupts off and without the lock ends at the scheduler lock or, before
   SMP release, at the release wait, and both spin loops poll here. A CPU
   spinning on the lock the requester holds therefore cannot deadlock it. */
static uint8_t cpu_online[ACPI_MAX_CPUS];
static volatile uint64_t rendezvous_active;   /* generation in progress, or 0 */
static volatile uint64_t rendezvous_released; /* generation whose CPUs may go */
static volatile uint64_t rendezvous_arrived, rendezvous_left;
static uint64_t rendezvous_generation;
static uint64_t rendezvous_seen[ACPI_MAX_CPUS];

static inline void serialize_cpu(void)
{
    uint32_t eax = 0, ebx, ecx = 0, edx;
    __asm__ volatile("cpuid" : "+a"(eax), "=b"(ebx), "+c"(ecx), "=d"(edx) : : "memory");
}

/* Join the rendezvous in progress, once per generation. Interrupts are off. */
static void rendezvous_join(void)
{
    uint64_t generation = __atomic_load_n(&rendezvous_active, __ATOMIC_ACQUIRE);
    if (!generation)
        return;
    struct acpi_cpu_local *local = current_cpu();
    uint64_t index = local ? local->index : 0;
    if (rendezvous_seen[index] == generation)
        return;
    rendezvous_seen[index] = generation;
    __atomic_fetch_add(&rendezvous_arrived, 1, __ATOMIC_ACQ_REL);
    while (__atomic_load_n(&rendezvous_released, __ATOMIC_ACQUIRE) != generation)
        __asm__ volatile("pause" ::: "memory");
    serialize_cpu();
    __atomic_fetch_add(&rendezvous_left, 1, __ATOMIC_RELEASE);
}

/* Subsystem locks (SMP_SCALING.md step 3). Each one is a test-and-set word
   in a native table, named from ASL by a constant ID; the word holds the
   owner's CPU index plus one. Lock order:
     - the scheduler lock first, then subsystem locks in increasing ID;
     - never the scheduler lock, and never a lower or equal ID, while a
       subsystem lock is held.
   A per-CPU mask of held IDs enforces it. A violation is reported on
   serial (LOCKORDER) and counted, then the operation goes ahead as
   requested, so a resulting deadlock still shows its cause. Waiters spin
   with interrupts off and poll the livepatch rendezvous as the scheduler
   lock's waiters do. */
#define SUBSYSTEM_LOCKS 16
static uint32_t subsystem_locks[SUBSYSTEM_LOCKS];
static uint64_t subsystem_spin_total;
static uint64_t lock_order_errors;
static uint32_t boot_held_locks; /* before this CPU's GS base is set */

static void fault_serial_write(const char *message);
static void fault_serial_hex(const char *label, uint64_t value);
uint64_t acpi_console_sync(void);

static uint32_t *held_locks(void)
{
    struct acpi_cpu_local *local = current_cpu();
    return local ? &local->held_locks : &boot_held_locks;
}

static void lock_order_report(const char *what, uint64_t id, uint64_t held, uint64_t site)
{
    if (__atomic_fetch_add(&lock_order_errors, 1, __ATOMIC_RELAXED) >= 16)
        return;
    struct acpi_cpu_local *local = current_cpu();
    acpi_console_sync();
    fault_serial_write("LOCKORDER ");
    fault_serial_write(what);
    fault_serial_hex(" cpu=0x", local ? local->index : UINT32_MAX);
    fault_serial_hex(" id=0x", id);
    fault_serial_hex(" held=0x", held);
    fault_serial_hex(" site=0x", site);
    fault_serial_write("\r\n");
}

uint64_t acpi_subsystem_lock(uint64_t id)
{
    uint64_t site = (uint64_t)__builtin_return_address(0);
    uint32_t *held = held_locks();
    if (id >= SUBSYSTEM_LOCKS) {
        lock_order_report("bad-id", id, *held, site);
        return 0;
    }
    /* Any held ID at or above this one breaks the increasing order; the
       same ID would deadlock on itself. */
    if (*held >> id)
        lock_order_report("order", id, *held, site);
    struct acpi_cpu_local *local = current_cpu();
    uint32_t mine = (local ? local->index : 0) + 1;
    uint32_t *word = &subsystem_locks[id];
    uint32_t expected = 0;
    if (!__atomic_compare_exchange_n(word, &expected, mine, 0,
                                     __ATOMIC_ACQUIRE, __ATOMIC_RELAXED)) {
        uint64_t start = profile_tsc();
        do {
            while (__atomic_load_n(word, __ATOMIC_RELAXED)) {
                __asm__ volatile("pause" ::: "memory");
                if (__atomic_load_n(&rendezvous_active, __ATOMIC_RELAXED))
                    rendezvous_join();
            }
            expected = 0;
        } while (!__atomic_compare_exchange_n(word, &expected, mine, 0,
                                              __ATOMIC_ACQUIRE, __ATOMIC_RELAXED));
        __atomic_fetch_add(&subsystem_spin_total, profile_tsc() - start, __ATOMIC_RELAXED);
    }
    *held |= 1u << id;
    return 0;
}

/* XSBN (Id): take lock Id unless this CPU already holds it. Returns 1 when
   it was taken here (release it with XSBU), 0 when already held. For locks
   whose holders nest, such as the mm lock around a syscall that faults pages
   in through UFLT. */
uint64_t acpi_subsystem_lock_nested(uint64_t id)
{
    if (id < SUBSYSTEM_LOCKS && (*held_locks() & (1u << id)))
        return 0;
    acpi_subsystem_lock(id);
    return 1;
}

/* XFFC (Kind): count a page fault (0) or syscall (1) completed without the
   scheduler lock. */
static uint64_t fast_faults, fast_syscalls;
uint64_t acpi_fast_fault_done(uint64_t kind)
{
    __atomic_fetch_add(kind ? &fast_syscalls : &fast_faults, 1, __ATOMIC_RELAXED);
    return 0;
}

uint64_t acpi_subsystem_unlock(uint64_t id)
{
    uint64_t site = (uint64_t)__builtin_return_address(0);
    uint32_t *held = held_locks();
    struct acpi_cpu_local *local = current_cpu();
    uint32_t mine = (local ? local->index : 0) + 1;
    if (id >= SUBSYSTEM_LOCKS || !(*held & (1u << id)) ||
        __atomic_load_n(&subsystem_locks[id], __ATOMIC_RELAXED) != mine) {
        /* Releasing a lock this CPU does not own would admit a second owner. */
        lock_order_report("not-owner", id, *held, site);
        return 0;
    }
    *held &= ~(1u << id);
    __atomic_store_n(&subsystem_locks[id], 0, __ATOMIC_RELEASE);
    return 0;
}

static void scheduler_acquire(uint64_t site)
{
    uint32_t held = *held_locks();
    if (held)
        lock_order_report("scheduler", 0, held, site);
    uint64_t start = profile_tsc();
    uint32_t spin_checks = 0;
    while (__atomic_exchange_n(&scheduler_locked, 1, __ATOMIC_ACQUIRE)) {
        while (__atomic_load_n(&scheduler_locked, __ATOMIC_RELAXED)) {
            __asm__ volatile("pause" ::: "memory");
            if (__atomic_load_n(&rendezvous_active, __ATOMIC_RELAXED))
                rendezvous_join();
            /* Keep timestamp reads out of the hot pause loop. */
            if (++spin_checks == 4096) {
                spin_checks = 0;
                scheduler_report_stall(profile_tsc() - start, site);
            }
        }
    }
    uint64_t got = profile_tsc();
    struct acpi_cpu_local *local = current_cpu();
    __atomic_store_n(&scheduler_owner_site, site, __ATOMIC_RELAXED);
    __atomic_store_n(&scheduler_owner_since, got, __ATOMIC_RELAXED);
    __atomic_store_n(&scheduler_owner_cpu, local ? local->index : UINT32_MAX,
                     __ATOMIC_RELEASE);
    __atomic_fetch_add(&lock_spin_total, got - start, __ATOMIC_RELAXED);

    // Other CPUs can recycle kernel mappings while this CPU is unlocked.
    // Task stacks and native task arguments remain mapped while in use.
    uint64_t *seen = &cpu_mapping_generation[local ? local->index : 0];
    if (*seen != kernel_mapping_generation) {
        uint64_t root;
        __asm__ volatile("mov %%cr3, %0; mov %0, %%cr3" : "=&r"(root) : : "memory");
        *seen = kernel_mapping_generation;
    }
    lock_profile[4] += profile_tsc() - got;
    lock_profile[1]++;
    lock_held_since = got;
}

static void scheduler_release(void)
{
    uint64_t held = profile_tsc() - lock_held_since;
    lock_profile[0] += held;
    if (held > lock_profile[3])
        lock_profile[3] = held;
    __atomic_store_n(&scheduler_owner_cpu, UINT32_MAX, __ATOMIC_RELEASE);
    __atomic_store_n(&scheduler_locked, 0, __ATOMIC_RELEASE);
}

/* Console bytes written by user tasks. Every COM1 access is a VM exit, about
   10 us a byte, so printing a log line under the scheduler lock stalled every
   CPU for milliseconds. Producers append under the scheduler lock; the bytes
   reach COM1 from CPUs that have just released it. Kernel messages print
   synchronously and drain the ring first, which keeps output in order. */
#define CONSOLE_RING (64 * 1024)
#define CONSOLE_DRAIN_BYTES 256 // per release, bounding the delay of the next task
static uint8_t console_ring[CONSOLE_RING];
static uint64_t console_head; // advanced by producers under the scheduler lock
static uint64_t console_tail; // advanced by the console_busy holder

static bool blk_poll_try(void);

static void console_out(uint8_t byte)
{
    uint8_t status;
    unsigned polls = 100000;
    do {
        __asm__ volatile("inb %1, %0" : "=a"(status) : "Nd"((uint16_t)0x3fd));
    } while (!(status & 0x20) && --polls);
    __asm__ volatile("outb %0, %1" : : "a"(byte), "Nd"((uint16_t)0x3f8));
}

static void console_drain(uint64_t limit)
{
    uint64_t tail = console_tail;
    uint64_t head = __atomic_load_n(&console_head, __ATOMIC_ACQUIRE);
    while (tail != head && limit--) {
        console_out(console_ring[tail % CONSOLE_RING]);
        ++tail;
    }
    __atomic_store_n(&console_tail, tail, __ATOMIC_RELEASE);
}

/* Called without the scheduler lock. Another CPU already draining is enough. */
static void console_drain_unlocked(void)
{
    if (__atomic_load_n(&console_tail, __ATOMIC_ACQUIRE) ==
        __atomic_load_n(&console_head, __ATOMIC_ACQUIRE))
        return;
    if (__atomic_exchange_n(&console_busy, 1, __ATOMIC_ACQUIRE))
        return;
    console_drain(CONSOLE_DRAIN_BYTES);
    __atomic_store_n(&console_busy, 0, __ATOMIC_RELEASE);
}

/* Print every queued byte now, waiting for a concurrent drainer to finish
   first. Called before a synchronous kernel byte and when the ring is full. */
uint64_t acpi_console_sync(void)
{
    if (__atomic_load_n(&console_tail, __ATOMIC_ACQUIRE) == console_head &&
        !__atomic_load_n(&console_busy, __ATOMIC_ACQUIRE))
        return 0;
    while (__atomic_exchange_n(&console_busy, 1, __ATOMIC_ACQUIRE))
        __asm__ volatile("pause" ::: "memory");
    console_drain(UINT64_MAX);
    __atomic_store_n(&console_busy, 0, __ATOMIC_RELEASE);
    return 0;
}

/* Queue Length bytes at a mapped kernel Source. Call with the scheduler lock held. */
uint64_t acpi_console_queue(uint64_t source, uint64_t length)
{
    const uint8_t *bytes = (const uint8_t *)source;
    while (length) {
        uint64_t head = console_head;
        uint64_t space = CONSOLE_RING - (head - __atomic_load_n(&console_tail, __ATOMIC_ACQUIRE));
        if (!space) {
            acpi_console_sync();
            continue;
        }
        uint64_t count = length < space ? length : space;
        for (uint64_t i = 0; i < count; ++i)
            console_ring[(head + i) % CONSOLE_RING] = bytes[i];
        __atomic_store_n(&console_head, head + count, __ATOMIC_RELEASE);
        bytes += count;
        length -= count;
    }
    return 0;
}

// Called with the lock held after a kernel mapping is removed or replaced.
uint64_t acpi_kernel_mapping_changed(void)
{
    kernel_mapping_generation++;
    return 0;
}

// Read (and, with bit 8, clear) a lock profile counter. Call with the lock held.
uint64_t acpi_lock_profile(uint64_t which)
{
    uint64_t index = which & 0xff, value;
    if (index == 2) {
        value = __atomic_load_n(&lock_spin_total, __ATOMIC_RELAXED);
        if (which & 0x100)
            __atomic_fetch_sub(&lock_spin_total, value, __ATOMIC_RELAXED);
        return value;
    }
    if (index == 5) {
        /* Collections skipped because an unlocked region was running. */
        static uint64_t skips_cleared;
        uint64_t total = aml_collection_skips();
        value = total - skips_cleared;
        if (which & 0x100)
            skips_cleared = total;
        return value;
    }
    if (index >= 6 && index <= 9) {
        /* Subsystem lock spin cycles; lock order violations; unlocked faults
           and syscalls. */
        uint64_t *counter = index == 6 ? &subsystem_spin_total
                          : index == 7 ? &lock_order_errors
                          : index == 8 ? &fast_faults : &fast_syscalls;
        value = __atomic_load_n(counter, __ATOMIC_RELAXED);
        if (which & 0x100)
            __atomic_fetch_sub(counter, value, __ATOMIC_RELAXED);
        return value;
    }
    if (index > 4)
        return 0;
    value = lock_profile[index];
    if (which & 0x100)
        lock_profile[index] = 0;
    return value;
}

/* XUEN: admit an unlocked ASL region, or return 0 while a collection is
   pending so the caller takes the locked path. See SMP_SCALING.md step 2. */
uint64_t acpi_unlocked_enter(void)
{
    return aml_unlocked_enter();
}

uint64_t acpi_unlocked_leave(void)
{
    aml_unlocked_leave();
    return 0;
}

uint64_t acpi_scheduler_unlock(void)
{
    scheduler_release();
    console_drain_unlocked();
    return 0;
}

uint64_t acpi_scheduler_lock(void)
{
    scheduler_acquire((uint64_t)__builtin_return_address(0));
    return 0;
}


static uint32_t aml_error_reports;

static uint32_t read_local_apic(uint32_t offset);
static void write_local_apic(uint32_t offset, uint32_t value);

/* An aborted step skips the rest of SSTP, including the EOI for the
   interrupt it was handling. Report it, and acknowledge whatever is still
   in service so this CPU keeps receiving its timer. */
static void aml_step_failed(int32_t status)
{
    struct acpi_cpu_local *local = current_cpu();
    uint32_t cpu = local ? local->index : 0;
    uint32_t isr = 0;
    for (uint32_t i = 0; i < 8; ++i)
        isr |= read_local_apic(0x100 + i * 0x10);
    if (aml_error_reports < 64) {
        ++aml_error_reports;
        console_drain(CONSOLE_RING);
        fault_serial_hex("AMLERR SSTP status=0x", (uint64_t)(uint32_t)status);
        fault_serial_hex(" cpu=0x", cpu);
        fault_serial_hex(" isr_any=0x", isr);
        fault_serial_write("\r\n");
    }
    for (uint32_t i = 0; i < 8 && isr; ++i) {
        isr = 0;
        for (uint32_t j = 0; j < 8; ++j)
            isr |= read_local_apic(0x100 + j * 0x10);
        if (isr)
            write_local_apic(0xB0, 0);
    }
}

uint64_t acpi_schedule_step(void)
{
    uint64_t result = 0;
    scheduler_acquire((uint64_t)__builtin_return_address(0));
    struct acpi_cpu_local *local = current_cpu();
    aml_context *ctx = local && local->aml ? local->aml : kernel_context;
    if (ctx) {
        int32_t status = aml_SSTP(ctx, &result);
        if (status)
            aml_step_failed(status);
    }
    scheduler_release();
    console_drain_unlocked();
    blk_poll_try();
    return result;
}

uint64_t acpi_online_cpu_count(void)
{
    return 1 + __atomic_load_n(&secondary_cpus_online, __ATOMIC_ACQUIRE);
}

static void cpu_id(uint32_t leaf, uint32_t subleaf, uint32_t regs[4])
{
    __asm__ volatile("cpuid"
                     : "=a"(regs[0]), "=b"(regs[1]), "=c"(regs[2]), "=d"(regs[3])
                     : "a"(leaf), "c"(subleaf));
}

uint64_t acpi_cpuid_register(uint64_t leaf, uint64_t reg)
{
    uint32_t regs[4];
    cpu_id((uint32_t)leaf, 0, regs);
    return regs[reg & 3];
}

uint64_t acpi_cpu_cache_register(uint64_t index, uint64_t reg)
{
    uint32_t regs[4];
    uint32_t leaf = 4;
    if (acpi_cpuid_register(0x80000000, 0) >= 0x8000001d) {
        cpu_id(0x8000001d, 0, regs);
        if (regs[0] & 31)
            leaf = 0x8000001d;
    }
    if (leaf == 4 && acpi_cpuid_register(0, 0) < 4)
        return 0;
    cpu_id(leaf, (uint32_t)index, regs);
    return regs[reg & 3];
}

uint64_t acpi_cpu_apic_id(uint64_t index)
{
    return cpu_locals[index].lapic_id;
}

/* Hardware CPUID names, using conventional /proc/cpuinfo spellings. */
static const struct {
    uint32_t leaf;
    uint8_t subleaf, reg;
    const char *names[32];
} cpu_feature_words[] = {
    {0x1, 0, 3, {
        [0] = "fpu", [1] = "vme", [2] = "de", [3] = "pse", [4] = "tsc", [5] = "msr",
        [6] = "pae", [7] = "mce", [8] = "cx8", [9] = "apic", [11] = "sep", [12] = "mtrr",
        [13] = "pge", [14] = "mca", [15] = "cmov", [16] = "pat", [17] = "pse36", [18] = "pn",
        [19] = "clflush", [21] = "dts", [22] = "acpi", [23] = "mmx", [24] = "fxsr",
        [25] = "sse", [26] = "sse2", [27] = "ss", [28] = "ht", [29] = "tm", [30] = "ia64",
        [31] = "pbe",
    }},
    {0x80000001, 0, 3, {
        [11] = "syscall", [19] = "mp", [20] = "nx", [22] = "mmxext", [25] = "fxsr_opt",
        [26] = "pdpe1gb", [27] = "rdtscp", [29] = "lm", [30] = "3dnowext", [31] = "3dnow",
    }},
    {0x1, 0, 2, {
        [0] = "pni", [1] = "pclmulqdq", [2] = "dtes64", [3] = "monitor", [4] = "ds_cpl",
        [5] = "vmx", [6] = "smx", [7] = "est", [8] = "tm2", [9] = "ssse3", [10] = "cid",
        [11] = "sdbg", [12] = "fma", [13] = "cx16", [14] = "xtpr", [15] = "pdcm",
        [17] = "pcid", [18] = "dca", [19] = "sse4_1", [20] = "sse4_2", [21] = "x2apic",
        [22] = "movbe", [23] = "popcnt", [24] = "tsc_deadline_timer", [25] = "aes",
        [26] = "xsave", [27] = "osxsave", [28] = "avx", [29] = "f16c", [30] = "rdrand",
        [31] = "hypervisor",
    }},
    {0x80000001, 0, 2, {
        [0] = "lahf_lm", [1] = "cmp_legacy", [2] = "svm", [3] = "extapic", [4] = "cr8_legacy",
        [5] = "abm", [6] = "sse4a", [7] = "misalignsse", [8] = "3dnowprefetch", [9] = "osvw",
        [10] = "ibs", [11] = "xop", [12] = "skinit", [13] = "wdt", [15] = "lwp", [16] = "fma4",
        [17] = "tce", [19] = "nodeid_msr", [21] = "tbm", [22] = "topoext",
        [23] = "perfctr_core", [24] = "perfctr_nb", [26] = "bpext", [27] = "ptsc",
        [28] = "perfctr_llc", [29] = "mwaitx",
    }},
    {0x7, 0, 1, {
        [0] = "fsgsbase", [1] = "tsc_adjust", [2] = "sgx", [3] = "bmi1", [4] = "hle",
        [5] = "avx2", [7] = "smep", [8] = "bmi2", [9] = "erms", [10] = "invpcid", [11] = "rtm",
        [12] = "cqm", [14] = "mpx", [15] = "rdt_a", [16] = "avx512f", [17] = "avx512dq",
        [18] = "rdseed", [19] = "adx", [20] = "smap", [21] = "avx512ifma", [23] = "clflushopt",
        [24] = "clwb", [25] = "intel_pt", [26] = "avx512pf", [27] = "avx512er",
        [28] = "avx512cd", [29] = "sha_ni", [30] = "avx512bw", [31] = "avx512vl",
    }},
    {0xd, 1, 0, {
        [0] = "xsaveopt", [1] = "xsavec", [2] = "xgetbv1", [3] = "xsaves", [4] = "xfd",
    }},
    {0x7, 1, 0, {
        [0] = "sha512", [1] = "sm3", [2] = "sm4", [4] = "avx_vnni", [5] = "avx512_bf16",
        [6] = "lass", [17] = "fred", [26] = "lam",
    }},
    {0x80000008, 0, 1, {
        [0] = "clzero", [1] = "irperf", [2] = "xsaveerptr", [4] = "rdpru", [9] = "wbnoinvd",
        [23] = "amd_ppin", [25] = "virt_ssbd", [27] = "cppc", [31] = "brs",
    }},
    {0x6, 0, 0, {
        [0] = "dtherm", [1] = "ida", [2] = "arat", [4] = "pln", [6] = "pts", [7] = "hwp",
        [8] = "hwp_notify", [9] = "hwp_act_window", [10] = "hwp_epp", [11] = "hwp_pkg_req",
        [19] = "hfi",
    }},
    {0x8000000a, 0, 3, {
        [0] = "npt", [1] = "lbrv", [2] = "svm_lock", [3] = "nrip_save", [4] = "tsc_scale",
        [5] = "vmcb_clean", [6] = "flushbyasid", [7] = "decodeassists", [10] = "pausefilter",
        [12] = "pfthreshold", [13] = "avic", [15] = "v_vmsave_vmload", [16] = "vgif",
        [18] = "x2avic", [20] = "v_spec_ctrl", [25] = "vnmi",
    }},
    {0x7, 0, 2, {
        [1] = "avx512vbmi", [2] = "umip", [3] = "pku", [4] = "ospke", [5] = "waitpkg",
        [6] = "avx512_vbmi2", [8] = "gfni", [9] = "vaes", [10] = "vpclmulqdq",
        [11] = "avx512_vnni", [12] = "avx512_bitalg", [13] = "tme", [14] = "avx512_vpopcntdq",
        [16] = "la57", [22] = "rdpid", [24] = "bus_lock_detect", [25] = "cldemote",
        [27] = "movdiri", [28] = "movdir64b", [29] = "enqcmd", [30] = "sgx_lc",
    }},
    {0x7, 0, 3, {
        [2] = "avx512_4vnniw", [3] = "avx512_4fmaps", [4] = "fsrm",
        [8] = "avx512_vp2intersect", [10] = "md_clear", [14] = "serialize", [16] = "tsxldtrk",
        [18] = "pconfig", [19] = "arch_lbr", [20] = "ibt", [22] = "amx_bf16",
        [23] = "avx512_fp16", [24] = "amx_tile", [25] = "amx_int8", [28] = "flush_l1d",
        [29] = "arch_capabilities",
    }},
    {0x8000001f, 0, 0, {
        [0] = "sme", [1] = "sev", [3] = "sev_es", [4] = "sev_snp", [14] = "debug_swap",
        [28] = "svsm",
    }},
    {0x80000007, 0, 3, {[8] = "constant_tsc"}},
};

uint64_t acpi_cpu_feature_names(uint64_t address)
{
    char *start = (char *)(uintptr_t)address;
    char *out = start;
    uint32_t basic = acpi_cpuid_register(0, 0);
    uint32_t extended = acpi_cpuid_register(0x80000000, 0);
    for (size_t i = 0; i < sizeof(cpu_feature_words) / sizeof(cpu_feature_words[0]); ++i) {
        uint32_t leaf = cpu_feature_words[i].leaf;
        uint32_t subleaf = cpu_feature_words[i].subleaf;
        if (leaf > ((leaf & 0x80000000) ? extended : basic) ||
            (leaf == 7 && subleaf > acpi_cpuid_register(7, 0)))
            continue;
        uint32_t regs[4];
        cpu_id(leaf, subleaf, regs);
        for (unsigned bit = 0; bit < 32; ++bit) {
            const char *name = cpu_feature_words[i].names[bit];
            if (!(regs[cpu_feature_words[i].reg] & (UINT32_C(1) << bit)) || !name)
                continue;
            if (out != start)
                *out++ = ' ';
            while (*name)
                *out++ = *name++;
        }
    }
    return (uint64_t)(out - start);
}

/* CPUID leaf 0x16 reports the processor's advertised base frequency in MHz.
 * A zero result means the CPU does not provide that information. */
uint64_t acpi_cpu_base_frequency_mhz(void)
{
    uint32_t eax, ebx, ecx, edx;
    __asm__ volatile("cpuid"
                     : "=a"(eax), "=b"(ebx), "=c"(ecx), "=d"(edx)
                     : "a"(0), "c"(0));
    if (eax < 0x16)
        return 0;
    __asm__ volatile("cpuid"
                     : "=a"(eax), "=b"(ebx), "=c"(ecx), "=d"(edx)
                     : "a"(0x16), "c"(0));
    return eax & 0xFFFF;
}

uint64_t acpi_current_cpu_id(void)
{
    struct acpi_cpu_local *local = current_cpu();
    return local ? local->index : 0;
}

uint64_t acpi_last_fault_vector(void)
{
    struct acpi_cpu_local *local = current_cpu();
    return local ? local->last_fault_vector : 0;
}

uint64_t acpi_last_fault_rip(void)
{
    struct acpi_cpu_local *local = current_cpu();
    return local ? local->last_fault_rip : 0;
}

static void set_msr(uint32_t index, uint64_t value)
{
    __asm__ volatile("wrmsr" : : "a"((uint32_t)value),
                     "d"((uint32_t)(value >> 32)), "c"(index) : "memory");
}

static uint64_t read_msr(uint32_t index)
{
    uint32_t low, high;
    __asm__ volatile("rdmsr" : "=a"(low), "=d"(high) : "c"(index) : "memory");
    return low | ((uint64_t)high << 32);
}

static void install_cpu_gs(struct acpi_cpu_local *local)
{
    set_msr(0xC0000101, (uintptr_t)local); // IA32_GS_BASE
    set_msr(0xC0000102, 0);                // IA32_KERNEL_GS_BASE: user GS
}

static void make_tss_descriptor(struct acpi_cpu_local *local)
{
    uint64_t base = (uintptr_t)local->private_tss;
    uint64_t limit = ACPI_TSS_BYTES - 1;
    local->gdt[5] = (limit & 0xFFFF) | ((base & 0xFFFFFF) << 16) |
                    (UINT64_C(0x89) << 40) | ((limit & 0xF0000) << 32) |
                    ((base & UINT64_C(0xFF000000)) << 32);
    local->gdt[6] = base >> 32;
    *(uint16_t *)(local->private_tss + 102) = ACPI_TSS_BYTES;
    *(uint16_t *)local->gdtr = sizeof(local->gdt) - 1;
    *(uint64_t *)(local->gdtr + 2) = (uintptr_t)local->gdt;
    *(uint16_t *)local->idtr = ACPI_IDT_BYTES - 1;
    *(uint64_t *)(local->idtr + 2) = (uintptr_t)local->idt;
}

static uint32_t read_local_apic(uint32_t offset)
{
    if (scheduler_x2apic)
        return (uint32_t)read_msr(0x800 + (offset >> 4));
    return *(volatile uint32_t *)(scheduler_lapic_virtual + offset);
}

static void write_local_apic(uint32_t offset, uint32_t value)
{
    if (scheduler_x2apic) {
        set_msr(0x800 + (offset >> 4), value);
    } else {
        volatile uint32_t *reg = (volatile uint32_t *)(scheduler_lapic_virtual + offset);
        *reg = value;
    }
}

static void configure_local_apic_timer(void)
{
    uint64_t apic_base = read_msr(0x1B);
    apic_base |= UINT64_C(1) << 11;
    if (scheduler_x2apic)
        apic_base |= UINT64_C(1) << 10;
    set_msr(0x1B, apic_base);
    write_local_apic(0x80, 0);
    write_local_apic(0x350, 0x10000);
    write_local_apic(0x360, 0x10000);
    write_local_apic(0x370, 0x10000 | 0xFE);
    write_local_apic(0x3E0, 3); // divide by 16
    write_local_apic(0x320, 0x20000 | 0x21); // periodic, scheduler tick
    write_local_apic(0xF0, 0x100 | 0xFF); // enable local APIC
    write_local_apic(0x380, (uint32_t)scheduler_timer_ticks);
}

static void configure_syscall_msrs(void)
{
    set_msr(0xC0000081, (UINT64_C(0x10) << 48) | (UINT64_C(0x08) << 32));
    set_msr(0xC0000082, syscall_entry_address);
    set_msr(0xC0000084, UINT32_MAX);
    set_msr(0xC0000080, read_msr(0xC0000080) | 1);
}

static _Noreturn void acpi_secondary_cpu(struct limine_mp_info *cpu)
{
    __asm__ volatile("cli" ::: "memory");
    struct acpi_cpu_local *local = NULL;
    for (uint64_t i = 0; i < cpu_count; ++i)
        if (cpu_locals[i].info == cpu) { local = &cpu_locals[i]; break; }
    if (!local)
        for (;;) __asm__ volatile("cli; hlt" ::: "memory");

    acpi_load_cpu_tables(local->gdtr, local->idtr, 0x28, local);
    acpi_enable_cpu_features();
    configure_syscall_msrs();
    __atomic_store_n(&cpu_online[local->index], 1, __ATOMIC_RELEASE);
    __atomic_add_fetch(&secondary_cpus_online, 1, __ATOMIC_RELEASE);
    while (!__atomic_load_n(&smp_release, __ATOMIC_ACQUIRE)) {
        __asm__ volatile("pause" ::: "memory");
        rendezvous_join();
    }

    configure_local_apic_timer();
    for (;;)
        (void)acpi_schedule_step();
}

uint64_t acpi_smp_init(uint64_t gdt_address, uint64_t idt_address,
                       uint64_t bsp_tss_address, uint64_t syscall_entry)
{
    syscall_entry_address = syscall_entry;
    const struct limine_mp_response *mp = mp_request.response;
    uint64_t reported = mp && mp->cpus ? mp->cpu_count : 1;
    cpu_count = reported < ACPI_MAX_CPUS ? reported : ACPI_MAX_CPUS;
    if (!cpu_count) cpu_count = 1;

    uint64_t bsp_id = mp ? mp->bsp_lapic_id : 0;
    struct acpi_cpu_local *bsp = &cpu_locals[0];
    bsp->self = bsp;
    bsp->index = 0;
    bsp->lapic_id = (uint32_t)bsp_id;
    bsp->tss = bsp_tss_address;
    bsp->aml = kernel_context;
    cpu_online[0] = 1;
    uint64_t slot = 1;
    for (uint64_t i = 0; i < reported && slot < cpu_count; ++i) {
        struct limine_mp_info *info = mp && mp->cpus ? mp->cpus[i] : NULL;
        if (!info || info->lapic_id == bsp_id) continue;
        struct acpi_cpu_local *local = &cpu_locals[slot];
        local->self = local;
        local->index = (uint32_t)slot;
        local->info = info;
        local->lapic_id = info->lapic_id;
        const uint64_t *source_gdt = (const uint64_t *)(uintptr_t)gdt_address;
        for (unsigned j = 0; j < 5; ++j) local->gdt[j] = source_gdt[j];
        const uint8_t *source_idt = (const uint8_t *)(uintptr_t)idt_address;
        for (unsigned j = 0; j < ACPI_IDT_BYTES; ++j) local->idt[j] = source_idt[j];
        local->tss = (uintptr_t)local->private_tss;
        make_tss_descriptor(local);
        /* Without its own allocation list, an AP's method-scoped temporaries
           would interleave with every other CPU's on one list. */
        local->aml = kernel_context ? aml_context_fork(kernel_context) : NULL;
        if (kernel_context && !local->aml)
            continue;
        ++slot;
    }
    cpu_count = slot;
    install_cpu_gs(bsp);
    for (uint64_t i = 1; i < cpu_count; ++i) {
        struct acpi_cpu_local *local = &cpu_locals[i];
        if (local->info)
            __atomic_store_n(&local->info->goto_address, acpi_secondary_cpu,
                             __ATOMIC_RELEASE);
    }
    for (volatile uint64_t spin = 0;
         spin < UINT64_C(100000000) && acpi_online_cpu_count() < cpu_count;
         ++spin)
        __asm__ volatile("pause" ::: "memory");
    return acpi_online_cpu_count();
}

uint64_t acpi_smp_timer(uint64_t ticks, uint64_t lapic_virtual, uint64_t x2apic)
{
    scheduler_timer_ticks = ticks;
    scheduler_lapic_virtual = lapic_virtual;
    scheduler_x2apic = (uint32_t)x2apic;
    return 0;
}

uint64_t acpi_smp_release(void)
{
    __atomic_store_n(&smp_release, 1, __ATOMIC_RELEASE);
    return acpi_online_cpu_count();
}

struct framebuffer {
    void *address;
    uint64_t width, height, pitch;
    uint16_t bpp;
    uint8_t memory_model;
    uint8_t red_size, red_shift, green_size, green_shift, blue_size, blue_shift;
};

struct framebuffer_response {
    uint64_t revision, count;
    const struct framebuffer *const *buffers;
};

REQUEST(".limine_requests")
static volatile struct {
    uint64_t id[4], revision;
    const struct framebuffer_response *response;
} framebuffer_request = { .id = LIMINE_ID(0x9d5827dcd881dd75, 0xa3148604f6fab11b) };

struct module_file {
    uint64_t revision;
    const uint8_t *address;
    uint64_t size;
    const char *path;
    const char *command;
};

struct module_response {
    uint64_t revision, count;
    const struct module_file *const *files;
};

REQUEST(".limine_requests")
static volatile struct {
    uint64_t id[4], revision;
    const struct module_response *response;
} module_request = { .id = LIMINE_ID(0x3e7e279702be32af, 0xca1c4f3bd1280cee) };

REQUEST(".limine_requests_end")
static volatile uint64_t requests_end[] = {
    0xadc0e0531bb10d03, 0x9572709f31764c62
};

extern const uint8_t acpi_initramfs_start[], acpi_initramfs_end[];
int32_t aml_KERN(aml_context *, uint64_t *, uint64_t rsdp,
                 uint64_t initramfs, uint64_t initramfs_size,
                 uint64_t module_name, uint64_t module_command,
                 uint64_t boot_addresses);

enum {
    USABLE = 0,
    ACPI_RECLAIMABLE = 2,
    ACPI_NVS = 3,
    RESERVED_MAPPED = 8,
};

#define PAGE_SIZE UINT64_C(4096)

static const struct memory_map_response *boot_memory_map;
static uint64_t direct_map_offset;

static const struct framebuffer *console_framebuffer;
static uint32_t console_white;
static uint64_t framebuffer_shadow;
static uint64_t shadow_range = UINT64_MAX;
static uint64_t shadow_base;

uint64_t acpi_page_range(uint64_t index, uint64_t field);

static void reserve_framebuffer_shadow(uint64_t bytes)
{
    if (!direct_map_offset || !boot_memory_map || bytes > UINT64_MAX - (PAGE_SIZE - 1))
        return;

    uint64_t size = (bytes + PAGE_SIZE - 1) & ~(PAGE_SIZE - 1);
    for (uint64_t i = 0; i < boot_memory_map->count; ++i) {
        uint64_t first = acpi_page_range(i, 0);
        uint64_t limit = acpi_page_range(i, 1);
        if (first && size <= limit - first) {
            // Carve cached RAM from the top of this range before ASL allocates pages.
            shadow_base = limit - size;
            shadow_range = i;
            framebuffer_shadow = direct_map_offset + shadow_base;
            return;
        }
    }
}

static uint32_t framebuffer_mask(unsigned size, unsigned shift, unsigned bpp)
{
    if (!size || shift >= bpp || size > bpp - shift)
        return 0;
    return (uint32_t)(((UINT64_C(1) << size) - 1) << shift);
}

static void select_framebuffer(void)
{
    const struct framebuffer_response *response = framebuffer_request.response;
    if (!response)
        return;

    for (uint64_t i = 0; i < response->count; ++i) {
        const struct framebuffer *fb = response->buffers[i];
        if (!fb || !fb->address || fb->memory_model != 1 ||
            (fb->bpp != 24 && fb->bpp != 32) || fb->width < 8 || fb->height < 16)
            continue;

        uint64_t bytes = fb->bpp / 8;
        if (fb->width > fb->pitch / bytes ||
            fb->height > (UINT64_MAX - (uintptr_t)fb->address) / fb->pitch)
            continue;

        uint32_t red = framebuffer_mask(fb->red_size, fb->red_shift, fb->bpp);
        uint32_t green = framebuffer_mask(fb->green_size, fb->green_shift, fb->bpp);
        uint32_t blue = framebuffer_mask(fb->blue_size, fb->blue_shift, fb->bpp);
        if (!red || !green || !blue || (red & green) || (red & blue) || (green & blue))
            continue;

        console_framebuffer = fb;
        console_white = red | green | blue;
        reserve_framebuffer_shadow(fb->pitch * fb->height);
        return;
    }
}

/* Return the validated geometry and packed foreground color to ASL. */
uint64_t acpi_framebuffer_info(uint64_t field)
{
    const struct framebuffer *fb = console_framebuffer;
    if (!fb)
        return 0;

    switch (field) {
    case 0: return (uintptr_t)fb->address;
    case 1: return fb->width;
    case 2: return fb->height;
    case 3: return fb->pitch;
    case 4: return fb->bpp / 8;
    case 5: return console_white;
    case 6: return fb->red_shift;
    case 7: return fb->green_shift;
    case 8: return fb->blue_shift;
    case 9: return fb->red_size;
    case 10: return fb->green_size;
    case 11: return fb->blue_size;
    default: return 0;
    }
}

/* Copy forward for scrolling, or clear when source is zero. */
static void framebuffer_transfer(uint64_t destination, uint64_t source, uint64_t bytes)
{
    if (!((destination | source) & 3)) {
        uint64_t words = bytes / 4;
        if (source) {
            __asm__ volatile("rep movsl" : "+D"(destination), "+S"(source), "+c"(words)
                             : : "memory");
        } else {
            __asm__ volatile("rep stosl" : "+D"(destination), "+c"(words) : "a"(0) : "memory");
        }
        bytes %= 4;
    }

    if (source) {
        __asm__ volatile("rep movsb" : "+D"(destination), "+S"(source), "+c"(bytes)
                         : : "memory");
    } else {
        __asm__ volatile("rep stosb" : "+D"(destination), "+c"(bytes) : "a"(0) : "memory");
    }
}

/* Copy between a mapped scanout page and a validated kernel source. */
uint64_t acpi_framebuffer_copy(uint64_t destination, uint64_t source, uint64_t bytes)
{
    framebuffer_transfer(destination, source, bytes);
    return 0;
}

/* Framebuffer presents translate user pages under the scheduler lock and
   queue the resulting spans here; acpi_framebuffer_flush copies them with the
   lock dropped. The copy is most of a present (milliseconds per frame), and
   it only reads user memory through the direct map and writes the scanout
   mapping, both of which stay mapped. A user page freed meanwhile can at
   worst put stale pixels on screen. Each CPU queues privately. */
#define FB_SPANS 1024
#define FB_UNLOCKED_BYTES (64 * 1024) // smaller presents are not worth a relock
struct fb_span { uint64_t destination, source, bytes; };
static struct fb_span fb_spans[ACPI_MAX_CPUS][FB_SPANS];
static uint32_t fb_span_count[ACPI_MAX_CPUS];
static uint64_t fb_span_bytes[ACPI_MAX_CPUS];

static unsigned fb_span_cpu(void)
{
    struct acpi_cpu_local *local = current_cpu();
    return local ? local->index : 0;
}

/* Called with the scheduler lock held; returns with it held. */
uint64_t acpi_framebuffer_flush(void)
{
    unsigned cpu = fb_span_cpu();
    uint32_t count = fb_span_count[cpu];
    if (!count)
        return 0;
    int unlock = fb_span_bytes[cpu] >= FB_UNLOCKED_BYTES &&
                 __atomic_load_n(&smp_release, __ATOMIC_ACQUIRE);
    if (unlock)
        scheduler_release();
    for (uint32_t i = 0; i < count; ++i)
        framebuffer_transfer(fb_spans[cpu][i].destination, fb_spans[cpu][i].source,
                             fb_spans[cpu][i].bytes);
    if (unlock)
        scheduler_acquire((uint64_t)__builtin_return_address(0));
    fb_span_count[cpu] = 0;
    fb_span_bytes[cpu] = 0;
    return 0;
}

/* Queue a copy of Bytes from a direct-map Source to a scanout Destination. */
uint64_t acpi_framebuffer_queue(uint64_t destination, uint64_t source, uint64_t bytes)
{
    unsigned cpu = fb_span_cpu();
    if (!bytes)
        return 0;
    uint32_t count = fb_span_count[cpu];
    if (count) {
        struct fb_span *last = &fb_spans[cpu][count - 1];
        if (last->destination + last->bytes == destination &&
            last->source + last->bytes == source) {
            last->bytes += bytes;
            fb_span_bytes[cpu] += bytes;
            return 0;
        }
    }
    if (count == FB_SPANS) {
        acpi_framebuffer_flush();
        count = 0;
    }
    fb_spans[cpu][count] = (struct fb_span){destination, source, bytes};
    fb_span_count[cpu] = count + 1;
    fb_span_bytes[cpu] += bytes;
    return 0;
}

static uint64_t shadow_address(uint64_t address)
{
    return framebuffer_shadow + (address - (uintptr_t)console_framebuffer->address);
}

/* Draw eight pixels from an LSB-first glyph row, with ink in the low word. */
uint64_t acpi_pixel_row(uint64_t address, uint64_t bits, uint64_t colors, uint64_t bytes)
{
    uint32_t ink = (uint32_t)colors;
    uint32_t paper = (uint32_t)(colors >> 32);
    uint64_t target = framebuffer_shadow ? shadow_address(address) : address;
    if (bytes == 4 && !(target & 3)) {
        volatile uint32_t *pixels = (volatile uint32_t *)target;
        for (unsigned i = 0; i < 8; ++i)
            pixels[i] = (bits & (1u << i)) ? ink : paper;
    } else {
        volatile uint8_t *pixels = (volatile uint8_t *)target;
        for (unsigned i = 0; i < 8; ++i) {
            uint64_t color = (bits & (1u << i)) ? ink : paper;
            for (uint64_t byte = 0; byte < bytes; ++byte)
                *pixels++ = (uint8_t)(color >> (8 * byte));
        }
    }
    if (framebuffer_shadow)
        framebuffer_transfer(address, target, 8 * bytes);
    return 0;
}

uint64_t acpi_framebuffer_blit(uint64_t destination, uint64_t source, uint64_t bytes)
{
    if (!console_framebuffer)
        return 0;
    const uint64_t framebuffer_start = (uintptr_t)console_framebuffer->address;
    const uint64_t framebuffer_size = console_framebuffer->pitch * console_framebuffer->height;
    const uint64_t framebuffer_end = framebuffer_start + framebuffer_size;
    if (destination < framebuffer_start || destination > framebuffer_end ||
        bytes > framebuffer_end - destination) {
        if (source >= framebuffer_start && source <= framebuffer_end &&
            bytes <= framebuffer_end - source)
            framebuffer_transfer(destination, framebuffer_shadow ? shadow_address(source) : source,
                                 bytes);
        return 0;
    }

    if (framebuffer_shadow) {
        uint64_t target = shadow_address(destination);
        if (source >= framebuffer_start && source <= framebuffer_end &&
            bytes <= framebuffer_end - source)
            source = shadow_address(source);
        else if (source) {
            framebuffer_transfer(target, source, bytes);
            source = target;
        }
        framebuffer_transfer(target, source, bytes);
        source = source ? target : 0;
    }
    framebuffer_transfer(destination, source, bytes);
    return 0;
}

/* Select an allocator boundary (0–1) or a raw Limine field (2–4). */
uint64_t acpi_page_range(uint64_t index, uint64_t field)
{
    if (!boot_memory_map || index >= boot_memory_map->count)
        return UINT64_MAX;

    const struct memory_map_entry *entry = boot_memory_map->entries[index];
    switch (field) {
    case 2: return entry->base;
    case 3: return entry->length;
    case 4: return entry->type;
    }

    if (entry->type != USABLE || entry->length > UINT64_MAX - entry->base ||
        entry->base > UINT64_MAX - (PAGE_SIZE - 1))
        return 0;

    uint64_t first = (entry->base + PAGE_SIZE - 1) & ~(PAGE_SIZE - 1);
    uint64_t limit = (entry->base + entry->length) & ~(PAGE_SIZE - 1);
    if (index == shadow_range)
        limit = shadow_base;
    if (!first)
        first = PAGE_SIZE;
    if (first >= limit || limit - 1 > UINT64_MAX - direct_map_offset)
        return 0;

    return field ? limit : first;
}

/* Physical page frontier shared by the ASL page allocator and the kernel
   heap (early-memory.c). Fresh ASL pages come from the bottom of the usable
   ranges upward (acpi_page_bump); heap chunks come from the top downward
   (acpi_heap_take). Memory runs out only when the two meet, so the heap can
   grow into all of free RAM instead of being a fixed arena. Pages the ASL
   frees go on a free list (linked through each page's first qword) and never
   come back to the frontier. One native lock, the frontier lock, guards the
   frontier, the free list and the used-page count, so pages can be taken and
   returned from any CPU without the scheduler lock. It is a leaf lock: lock
   order is scheduler, subsystem locks, heap lock, then frontier lock. */
#define FRONTIER_RANGES 256
static uint32_t frontier_lock;
static uint64_t bump_index; /* range the bottom frontier is in */
static uint64_t bump_next;  /* next free address there, or 0 before it is entered */
static uint32_t bump_blocked;
static uint64_t page_free_head;   /* physical address of the first free page, or 0 */
static uint64_t page_free_hidden; /* the free list while bump_blocked hides it */
static uint64_t pages_used;       /* pages the ASL holds (PALC, PCON) */
static uint64_t heap_floor[FRONTIER_RANGES]; /* lowest heap address per range, or 0 */
static uint64_t heap_grown_bytes;

static void frontier_acquire(void)
{
    while (__atomic_exchange_n(&frontier_lock, 1, __ATOMIC_ACQUIRE))
        while (__atomic_load_n(&frontier_lock, __ATOMIC_RELAXED))
            __asm__ volatile("pause" ::: "memory");
}

static void frontier_release(void)
{
    __atomic_store_n(&frontier_lock, 0, __ATOMIC_RELEASE);
}

/* Usable bounds of range Index below any heap chunks taken from its top. */
static bool frontier_range(uint64_t index, uint64_t *first, uint64_t *limit)
{
    *first = acpi_page_range(index, 0);
    if (!*first || *first == UINT64_MAX)
        return false;
    *limit = acpi_page_range(index, 1);
    if (index < FRONTIER_RANGES && heap_floor[index])
        *limit = heap_floor[index];
    return *first < *limit;
}

/* Move the bottom frontier to a range with space. Frontier lock held. */
static bool frontier_bottom(uint64_t *next, uint64_t *limit)
{
    while (boot_memory_map && bump_index < boot_memory_map->count) {
        uint64_t first, end;
        if (frontier_range(bump_index, &first, &end)) {
            if (!bump_next)
                bump_next = first;
            if (bump_next < end) {
                *next = bump_next;
                *limit = end;
                return true;
            }
        }
        ++bump_index;
        bump_next = 0;
    }
    return false;
}

/* XPBM (Count, Below): take Count consecutive fresh pages from the bottom
   frontier's current range, count them as used (XPFR returns them one at a
   time), and return their physical base, or zero if that
   range cannot hold them (the caller drains its tail one page at a time) or
   if Below is nonzero and the base is not below it. Count zero returns the
   bytes left in the current range instead, moving past exhausted ranges. */
static uint64_t page_bump_locked(uint64_t count, uint64_t below)
{
    uint64_t result = 0, next, limit;
    if (!bump_blocked && frontier_bottom(&next, &limit)) {
        if (!count) {
            result = limit - next;
        } else if (count <= (limit - next) / PAGE_SIZE && (!below || next < below)) {
            result = next;
            bump_next = next + count * PAGE_SIZE;
            pages_used += count;
        }
    }
    return result;
}

uint64_t acpi_page_bump(uint64_t count, uint64_t below)
{
    frontier_acquire();
    uint64_t result = page_bump_locked(count, below);
    frontier_release();
    return result;
}

/* XPAL: one physical page, from the free list first, then the frontier.
   Its first qword (the free-list link) is zeroed; the rest is not. Returns
   zero when memory is exhausted. */
uint64_t acpi_page_alloc(void)
{
    frontier_acquire();
    uint64_t page = page_free_head;
    if (page) {
        uint64_t *link = (uint64_t *)(direct_map_offset + page);
        page_free_head = *link;
        *link = 0;
        ++pages_used;
    } else {
        page = page_bump_locked(1, 0);
    }
    frontier_release();
    return page;
}

/* XPFR (Page): return a page from XPAL or XPBM. The caller must own it and
   return it exactly once. */
uint64_t acpi_page_free(uint64_t page)
{
    if (!page || (page & (PAGE_SIZE - 1)))
        return 0;
    frontier_acquire();
    *(uint64_t *)(direct_map_offset + page) = page_free_head;
    page_free_head = page;
    --pages_used;
    frontier_release();
    return 0;
}

static uint64_t zero_stashed; /* pages in the per-CPU zeroed stashes (acpi_zero_fill) */

/* XPUS: pages the ASL holds, for free-memory totals. */
uint64_t acpi_pages_used(void)
{
    uint64_t used = __atomic_load_n(&pages_used, __ATOMIC_RELAXED);
    uint64_t stashed = __atomic_load_n(&zero_stashed, __ATOMIC_RELAXED);
    return used > stashed ? used - stashed : 0;
}

/* XPBX (Blocked): make page allocation report exhaustion (for the VRTX
   self-test) and return the previous setting. Blocking also sets the free
   list aside, so pages freed while blocked are the only ones XPAL returns;
   unblocking puts the hidden list back behind them. */
uint64_t acpi_page_bump_block(uint64_t blocked)
{
    frontier_acquire();
    uint64_t previous = bump_blocked;
    if (blocked && !previous) {
        page_free_hidden = page_free_head;
        page_free_head = 0;
    } else if (!blocked && previous && page_free_hidden) {
        uint64_t *tail = &page_free_head;
        while (*tail)
            tail = (uint64_t *)(direct_map_offset + *tail);
        *tail = page_free_hidden;
        page_free_hidden = 0;
    }
    bump_blocked = blocked ? 1 : 0;
    frontier_release();
    return previous;
}

/* Take Bytes (page multiple) of physically contiguous memory from the top
   frontier for the kernel heap. Returns its direct-map address, or zero. */
uint64_t acpi_heap_take(uint64_t bytes)
{
    if (!direct_map_offset || !boot_memory_map || !bytes ||
        bytes > UINT64_MAX - (PAGE_SIZE - 1))
        return 0;
    bytes = (bytes + PAGE_SIZE - 1) & ~(PAGE_SIZE - 1);
    uint64_t result = 0;
    frontier_acquire();
    uint64_t count = boot_memory_map->count < FRONTIER_RANGES ? boot_memory_map->count
                                                              : FRONTIER_RANGES;
    for (uint64_t i = count; !result && i > bump_index;) {
        --i;
        uint64_t first, end;
        if (!frontier_range(i, &first, &end))
            continue;
        uint64_t floor = i == bump_index && bump_next ? bump_next : first;
        if (end > floor && end - floor >= bytes) {
            heap_floor[i] = end - bytes;
            heap_grown_bytes += bytes;
            result = direct_map_offset + end - bytes;
        }
    }
    frontier_release();
    return result;
}

/* XHPG: pages the heap has taken from the frontier, for free-memory totals. */
uint64_t acpi_heap_pages(void)
{
    return __atomic_load_n(&heap_grown_bytes, __ATOMIC_RELAXED) / PAGE_SIZE;
}

/* Wakeups that code without the scheduler lock can request
   (SMP_SCALING.md step 6). Readiness marks: XWKA asks SKNT to recheck every
   socket, poll and epoll waiter (formerly SKCH = One); XWKB ORs the
   signature bits of changed objects (formerly SKCB, via SKCG). SKNT takes
   them with XWKT under the scheduler lock. A producer marks after its
   change, and a waiter tests and enqueues itself in one hold of the
   scheduler lock, so a mark taken by SKNT always finds either the change
   or the waiter.
   Run queue: XWKQ queues a task this CPU removed from its wait structure
   (exactly once) for SQAP; WKFL drains this CPU's queue under the lock.
   SSTP runs WKFL and SKNT after each XSLK when XWKP reports work, so an
   unlocked region that wakes anything must reach XSLK next. */
#define WAKE_QUEUE 64
static uint64_t wake_all, wake_bits;
static uint64_t wake_queue[ACPI_MAX_CPUS][WAKE_QUEUE];
static uint32_t wake_count[ACPI_MAX_CPUS];

uint64_t acpi_wake_all(void)
{
    __atomic_store_n(&wake_all, 1, __ATOMIC_SEQ_CST);
    return 0;
}

uint64_t acpi_wake_bits(uint64_t bits)
{
    __atomic_fetch_or(&wake_bits, bits, __ATOMIC_SEQ_CST);
    return 0;
}

/* XWKT (Which): take and clear the marks: 0 the recheck-all flag, 1 the bits. */
uint64_t acpi_wake_take(uint64_t which)
{
    return __atomic_exchange_n(which ? &wake_bits : &wake_all, 0, __ATOMIC_SEQ_CST);
}

/* XWKP: bit 0 when marks are pending, bit 1 when this CPU's queue is not empty. */
uint64_t acpi_wake_pending(void)
{
    uint64_t cpu = acpi_current_cpu_id();
    uint64_t result = (__atomic_load_n(&wake_all, __ATOMIC_ACQUIRE) |
                       __atomic_load_n(&wake_bits, __ATOMIC_ACQUIRE)) ? 1 : 0;
    if (cpu < ACPI_MAX_CPUS && wake_count[cpu])
        result |= 2;
    return result;
}

/* XWKQ (Task): queue a task for SQAP. Returns 0 when the queue is full; the
   caller must then wake it under the scheduler lock itself. */
uint64_t acpi_wake_queue(uint64_t task)
{
    uint64_t cpu = acpi_current_cpu_id();
    if (!task || cpu >= ACPI_MAX_CPUS || wake_count[cpu] >= WAKE_QUEUE)
        return 0;
    wake_queue[cpu][wake_count[cpu]++] = task;
    return 1;
}

/* XWKD: the oldest queued task of this CPU, or zero. */
uint64_t acpi_wake_dequeue(void)
{
    uint64_t cpu = acpi_current_cpu_id();
    if (cpu >= ACPI_MAX_CPUS || !wake_count[cpu])
        return 0;
    uint64_t task = wake_queue[cpu][0];
    for (uint32_t i = 1; i < wake_count[cpu]; ++i)
        wake_queue[cpu][i - 1] = wake_queue[cpu][i];
    --wake_count[cpu];
    return task;
}

uint64_t acpi_page_root(void)
{
    uint64_t cr4, cr3;
    __asm__ volatile("mov %%cr4, %0" : "=r"(cr4));
    if (!boot_memory_map || (cr4 & (UINT64_C(1) << 12))) /* LA57 */
        return 0;

    __asm__ volatile("mov %%cr3, %0" : "=r"(cr3) : : "memory");
    return cr3 & UINT64_C(0x000ffffffffff000);
}

uint64_t acpi_clear_page(uint64_t address)
{
    uint64_t count = PAGE_SIZE / 8;
    __asm__ volatile("rep stosq" : "+D"(address), "+c"(count) : "a"(0) : "memory");
    return 0;
}

/* Per-CPU stash of zeroed pages (SMP_SCALING.md step 5a). SSTP refills it
   after a user page fault, before it retakes the scheduler lock, so the
   zeroing that demand faults and fault-around need happens off that lock.
   Interrupts are off in kernel code, so the owning CPU is the only user of
   its stash and no lock is needed. Stashed pages are free memory: XPUS
   leaves them out (zero_stashed). */
#define ZERO_STASH 20 /* one fault-around block (16 pages) plus page tables */
static uint64_t zero_stash[ACPI_MAX_CPUS][ZERO_STASH];
static uint32_t zero_count[ACPI_MAX_CPUS];

/* XZFL: fill this CPU's stash. Returns the number of stashed pages. */
uint64_t acpi_zero_fill(void)
{
    uint64_t cpu = acpi_current_cpu_id();
    if (cpu >= ACPI_MAX_CPUS || !direct_map_offset)
        return 0;
    while (zero_count[cpu] < ZERO_STASH) {
        uint64_t page = acpi_page_alloc();
        if (!page)
            break;
        acpi_clear_page(direct_map_offset + page);
        zero_stash[cpu][zero_count[cpu]++] = page;
        __atomic_add_fetch(&zero_stashed, 1, __ATOMIC_RELAXED);
    }
    return zero_count[cpu];
}

/* XZPG: a zeroed physical page, from this CPU's stash or freshly allocated
   and cleared. Zero when memory is exhausted. */
uint64_t acpi_zero_page(void)
{
    uint64_t cpu = acpi_current_cpu_id();
    if (cpu < ACPI_MAX_CPUS && zero_count[cpu] &&
        !__atomic_load_n(&bump_blocked, __ATOMIC_RELAXED)) { /* VRTX sees exhaustion */
        __atomic_sub_fetch(&zero_stashed, 1, __ATOMIC_RELAXED);
        return zero_stash[cpu][--zero_count[cpu]];
    }
    uint64_t page = acpi_page_alloc();
    if (page)
        acpi_clear_page(direct_map_offset + page);
    return page;
}

/* Copy between disjoint, already mapped kernel addresses. */
uint64_t acpi_copy_memory(uint64_t destination, uint64_t source, uint64_t length)
{
    __asm__ volatile("rep movsb" : "+D"(destination), "+S"(source), "+c"(length) : : "memory");
    return 0;
}

/* One's-complement sum of the big-endian 16-bit words of length bytes at
 * address (an odd final byte is the high half of a word), added to initial
 * and folded to 16 bits. The Internet checksum is its complement. */
uint64_t acpi_checksum(uint64_t address, uint64_t length, uint64_t initial)
{
    const uint8_t *bytes = (const uint8_t *)address;
    uint64_t sum = (initial & 0xFFFFFFFF) + (initial >> 32);
    while (length >= 8) {
        uint64_t word;
        __builtin_memcpy(&word, bytes, 8);
        word = __builtin_bswap64(word);
        sum += (word >> 48) + ((word >> 32) & 0xFFFF) + ((word >> 16) & 0xFFFF) + (word & 0xFFFF);
        bytes += 8;
        length -= 8;
    }
    while (length >= 2) {
        sum += ((uint64_t)bytes[0] << 8) | bytes[1];
        bytes += 2;
        length -= 2;
    }
    if (length)
        sum += (uint64_t)bytes[0] << 8;
    while (sum >> 16)
        sum = (sum & 0xFFFF) + (sum >> 16);
    return sum;
}

#define ACPI_TLB_VECTOR 0x26

/* Vector 0x26 lands here from x86.S on a CPU that may be running user code. */
void acpi_tlb_shootdown_interrupt(void)
{
    uint64_t root;
    __asm__ volatile("mov %%cr3, %0; mov %0, %%cr3" : "=&r"(root) : : "memory");
    struct acpi_cpu_local *local = current_cpu();
    __atomic_fetch_add(&local->tlb_flushes, 1, __ATOMIC_RELEASE);
    write_local_apic(0xB0, 0);
}

static void send_ipi(uint32_t lapic_id, uint32_t vector)
{
    if (scheduler_x2apic) {
        set_msr(0x830, ((uint64_t)lapic_id << 32) | vector);
        return;
    }
    volatile uint32_t *low = (volatile uint32_t *)(scheduler_lapic_virtual + 0x300);
    volatile uint32_t *high = (volatile uint32_t *)(scheduler_lapic_virtual + 0x310);
    while (*low & (1u << 12))
        __asm__ volatile("pause");
    *high = lapic_id << 24;
    *low = vector;
}

/* Called with the scheduler lock held after user page-table entries for Root
   were changed. Interrupt every other CPU still running that address space,
   and wait until each has flushed its TLB or left user mode. CPUs that enter
   the address space later load CR3 and so see the new entries. */
uint64_t acpi_tlb_shootdown(uint64_t root)
{
    uint64_t seen[ACPI_MAX_CPUS];
    uint64_t targets = 0;
    struct acpi_cpu_local *self = current_cpu();
    if (!root || (!scheduler_lapic_virtual && !scheduler_x2apic))
        return 0;
    __atomic_thread_fence(__ATOMIC_SEQ_CST);
    for (uint64_t i = 0; i < cpu_count; i++) {
        struct acpi_cpu_local *cpu = &cpu_locals[i];
        if (cpu == self || cpu->user_cr3 != root)
            continue;
        seen[i] = __atomic_load_n(&cpu->tlb_flushes, __ATOMIC_ACQUIRE);
        targets |= UINT64_C(1) << i;
        send_ipi(cpu->lapic_id, ACPI_TLB_VECTOR);
    }
    for (uint64_t i = 0; i < cpu_count; i++) {
        if (!(targets & (UINT64_C(1) << i)))
            continue;
        struct acpi_cpu_local *cpu = &cpu_locals[i];
        while (cpu->user_cr3 == root &&
               __atomic_load_n(&cpu->tlb_flushes, __ATOMIC_ACQUIRE) == seen[i])
            __asm__ volatile("pause" ::: "memory");
    }
    return targets;
}

#define ACPI_RENDEZVOUS_VECTOR 0xF1

/* Vector 0xF1 from x86.S, on a CPU running user code or idle with interrupts
   on. Its priority class is above every device vector, whose EOI the ASL
   dispatcher sends later, so it is never held back behind one. */
void acpi_rendezvous_interrupt(void)
{
    rendezvous_join();
    write_local_apic(0xB0, 0);
}

/* Called with the scheduler lock held and interrupts off. Stop every other
   online CPU in rendezvous_join, run Work, serialize, release them, and wait
   until all have serialized. Returns the number of other CPUs stopped. */
uint64_t acpi_rendezvous(void (*work)(void *), void *argument)
{
    struct acpi_cpu_local *self = current_cpu();
    uint64_t self_index = self ? self->index : 0;
    uint64_t generation = ++rendezvous_generation, expected = 0;
    bool can_interrupt = scheduler_lapic_virtual || scheduler_x2apic;
    __atomic_store_n(&rendezvous_arrived, 0, __ATOMIC_RELAXED);
    __atomic_store_n(&rendezvous_left, 0, __ATOMIC_RELAXED);
    rendezvous_seen[self_index] = generation;
    __atomic_store_n(&rendezvous_active, generation, __ATOMIC_SEQ_CST);
    for (uint64_t i = 0; i < cpu_count; ++i) {
        if (i == self_index || !__atomic_load_n(&cpu_online[i], __ATOMIC_ACQUIRE))
            continue;
        ++expected;
        if (can_interrupt)
            send_ipi(cpu_locals[i].lapic_id, ACPI_RENDEZVOUS_VECTOR);
    }
    while (__atomic_load_n(&rendezvous_arrived, __ATOMIC_ACQUIRE) < expected)
        __asm__ volatile("pause" ::: "memory");
    work(argument);
    serialize_cpu();
    __atomic_store_n(&rendezvous_released, generation, __ATOMIC_RELEASE);
    while (__atomic_load_n(&rendezvous_left, __ATOMIC_ACQUIRE) < expected)
        __asm__ volatile("pause" ::: "memory");
    __atomic_store_n(&rendezvous_active, 0, __ATOMIC_RELEASE);
    return expected;
}

/* The direct-map alias of kernel virtual Address, from the current page
   tables, or 0 if it is not mapped. The direct map is writable and not
   executable, so kernel text is changed there and never mapped W+X. */
uint64_t acpi_kernel_alias(uint64_t address)
{
    if (!direct_map_offset)
        return 0;
    uint64_t table;
    __asm__ volatile("movq %%cr3, %0" : "=r"(table));
    for (int shift = 39; shift >= 12; shift -= 9) {
        uint64_t entry = *(volatile uint64_t *)(direct_map_offset + (table & 0x000ffffffffff000ull) +
                                                ((address >> shift) & 0x1ff) * 8);
        if (!(entry & 1))
            return 0;
        if (shift == 12 || (shift < 39 && (entry & 0x80))) {
            uint64_t page = UINT64_C(1) << shift;
            uint64_t physical = (entry & 0x000ffffffffff000ull & ~(page - 1)) | (address & (page - 1));
            return direct_map_offset + physical;
        }
        table = entry;
    }
    return 0;
}

static bool acpi_byte_mapped(uint64_t address)
{
    for (uint64_t i = 0; i < boot_memory_map->count; ++i) {
        const struct memory_map_entry *entry = boot_memory_map->entries[i];
        if (address < entry->base)
            break;
        if ((entry->type == ACPI_RECLAIMABLE || entry->type == ACPI_NVS ||
             entry->type == RESERVED_MAPPED) && address - entry->base < entry->length)
            return true;
    }
    return false;
}

/* Read little-endian firmware bytes through Limine's direct map. */
uint64_t acpi_read_memory(uint64_t address, uint64_t width)
{
    if (!boot_memory_map || !address || (width != 1 && width != 4 && width != 8) ||
        address > UINT64_MAX - direct_map_offset ||
        width - 1 > UINT64_MAX - direct_map_offset - address)
        return UINT64_MAX;

    uint64_t value = 0;
    for (uint64_t i = 0; i < width; ++i) {
        if (!acpi_byte_mapped(address + i))
            return UINT64_MAX;
        const uint8_t *byte = (const uint8_t *)(direct_map_offset + address + i);
        value |= (uint64_t)*byte << (i * 8);
    }
    return value;
}

extern const unsigned char acpi_vector_entries[];

static const struct module_file *boot_module(void)
{
    const struct module_response *response = module_request.response;
    return response && response->count ? response->files[0] : NULL;
}

static const char *boot_module_name(const struct module_file *file)
{
    if (!file || !file->path)
        return "";
    const char *name = file->path;
    for (const char *cursor = name; *cursor; ++cursor)
        if (*cursor == '/')
            name = cursor + 1;
    return name;
}

uint64_t acpi_image_word(uint64_t offset, uint64_t width)
{
    const struct module_file *file = boot_module();
    if (!file)
        return UINT64_MAX;
    if (!width)
        return file->size;
    if ((width != 1 && width != 2 && width != 4 && width != 8) ||
        offset > file->size || width > file->size - offset)
        return UINT64_MAX;

    uint64_t value = 0;
    for (uint64_t i = 0; i < width; ++i)
        value |= (uint64_t)file->address[offset + i] << (i * 8);
    return value;
}

uint64_t acpi_image_copy(uint64_t address, uint64_t offset, uint64_t length)
{
    const struct module_file *file = boot_module();
    if (!file || offset > file->size || length > file->size - offset)
        return 0;
    uint8_t *out = (uint8_t *)address;
    for (uint64_t i = 0; i < length; ++i)
        out[i] = file->address[offset + i];
    return 1;
}

extern void acpi_syscall_entry(void);

extern void acpi_task_exit(void);
extern void acpi_task_test(uint64_t *);
extern void acpi_smp_test_worker(uint64_t *);

/* Test-only native tasks exercise the same SMP preemption path as kernel work. */
void acpi_smp_test_worker(uint64_t *state)
{
    struct acpi_cpu_local *local = current_cpu();
    uint64_t cpu = local ? local->index : 0;
    uint64_t bit = UINT64_C(1) << cpu;
    __atomic_fetch_or(&state[0], bit, __ATOMIC_RELEASE);
    for (uint64_t spin = 0; spin < UINT64_C(10000000); ++spin) {
        if (__atomic_load_n(&state[0], __ATOMIC_ACQUIRE) & ~bit)
            break;
        __asm__ volatile("pause" ::: "memory");
    }

    for (uint64_t sample = 0; sample < UINT64_C(300000); ++sample) {
        uint64_t flags;
        __asm__ volatile("pushfq; popq %0; cli" : "=r"(flags) : : "memory");
        // Only another CPU can advance the counter within this sample.
        uint64_t before = __atomic_load_n(&state[3], __ATOMIC_RELAXED);
        uint64_t previous = __atomic_fetch_add(&state[3], 1, __ATOMIC_RELAXED);
        if (before != previous)
            __atomic_fetch_or(&state[1], UINT64_C(1) << current_cpu()->index,
                              __ATOMIC_RELAXED);
        __asm__ volatile("pushq %0; popfq" : : "r"(flags) : "memory", "cc");
    }
    __atomic_add_fetch(&state[2], 1, __ATOMIC_RELEASE);
}

uint64_t acpi_port_io(uint64_t address, uint64_t width, uint64_t value)
{
    uint16_t port = (uint16_t)address;
    uint32_t word;
    if (value == UINT64_MAX) {
        switch (width) {
        case 1: {
            uint8_t byte;
            __asm__ volatile("inb %1, %0" : "=a"(byte) : "Nd"(port) : "memory");
            return byte;
        }
        case 2: {
            uint16_t half;
            __asm__ volatile("inw %1, %0" : "=a"(half) : "Nd"(port) : "memory");
            return half;
        }
        case 4:
            __asm__ volatile("inl %1, %0" : "=a"(word) : "Nd"(port) : "memory");
            return word;
        }
    } else {
        switch (width) {
        case 1:
            __asm__ volatile("outb %0, %1" : : "a"((uint8_t)value), "Nd"(port) : "memory");
            break;
        case 2:
            __asm__ volatile("outw %0, %1" : : "a"((uint16_t)value), "Nd"(port) : "memory");
            break;
        case 4:
            __asm__ volatile("outl %0, %1" : : "a"((uint32_t)value), "Nd"(port) : "memory");
            break;
        }
    }
    return 0;
}

uint64_t acpi_mmio_dword(uint64_t address, uint64_t value)
{
    volatile uint32_t *word = (volatile uint32_t *)address;
    if (value == UINT64_MAX)
        return *word;
    *word = (uint32_t)value;
    return 0;
}

uint64_t acpi_has_apic(void)
{
    uint32_t eax = 1, ebx, ecx, edx;
    __asm__ volatile("cpuid" : "+a"(eax), "=b"(ebx), "=c"(ecx), "=d"(edx));
    return (edx >> 9) & 1;
}

uint64_t acpi_apic_msr(uint64_t index, uint64_t value)
{
    uint32_t low, high;
    if (value == UINT64_MAX) {
        __asm__ volatile("rdmsr" : "=a"(low), "=d"(high) : "c"((uint32_t)index) : "memory");
        return low | ((uint64_t)high << 32);
    }
    low = (uint32_t)value;
    high = (uint32_t)(value >> 32);
    __asm__ volatile("wrmsr" : : "a"(low), "d"(high), "c"((uint32_t)index) : "memory");
    return 0;
}

/* A fatal exception can interrupt code holding the scheduler lock. */
static void fault_serial_write(const char *message)
{
    while (*message) {
        uint8_t status;
        unsigned polls = 100000;
        do {
            __asm__ volatile("inb %1, %0" : "=a"(status) : "Nd"((uint16_t)0x3fd));
        } while (!(status & 0x20) && --polls);
        if (!polls)
            return;
        __asm__ volatile("outb %0, %1" : : "a"((uint8_t)*message++), "Nd"((uint16_t)0x3f8));
    }
}

static void fault_serial_hex(const char *label, uint64_t value)
{
    static const char hex[] = "0123456789abcdef";
    char digits[17];
    for (unsigned i = 0; i < 16; ++i)
        digits[i] = hex[(value >> (60 - 4 * i)) & 15];
    digits[16] = '\0';
    fault_serial_write(label);
    fault_serial_write(digits);
}

extern const char __kernel_text_start[], __kernel_text_end[];

/* Whether the current page tables map Arg0, walked through the direct map. */
static int fault_address_mapped(uint64_t address)
{
    if (!direct_map_offset)
        return 0;
    uint64_t table;
    __asm__ volatile("movq %%cr3, %0" : "=r"(table));
    for (int shift = 39; shift >= 12; shift -= 9) {
        uint64_t entry = *(volatile uint64_t *)(direct_map_offset + (table & 0x000ffffffffff000ull) +
                                                ((address >> shift) & 0x1ff) * 8);
        if (!(entry & 1))
            return 0;
        if (shift < 39 && (entry & 0x80))
            return 1;
        table = entry;
    }
    return 1;
}

/* Kernel text addresses on the interrupted stack: a conservative backtrace. */
static void fault_scan_stack(uint64_t rsp)
{
    const uint64_t text_start = (uint64_t)__kernel_text_start;
    const uint64_t text_end = (uint64_t)__kernel_text_end;
    unsigned found = 0;
    rsp &= ~7ull;
    for (unsigned i = 0; i < 2048 && found < 48; ++i, rsp += 8) {
        if ((i == 0 || !(rsp & 0xfff)) && !fault_address_mapped(rsp))
            break;
        uint64_t value = *(volatile uint64_t *)rsp;
        if (value >= text_start && value < text_end) {
            fault_serial_hex("  stack 0x", rsp);
            fault_serial_hex(" -> 0x", value);
            fault_serial_write("\r\n");
            ++found;
        }
    }
}

void acpi_log_fatal_vector(uint64_t vector, uint64_t rip, uint64_t error,
                           uint64_t cs, uint64_t cr2, uint64_t rsp)
{
    console_drain(CONSOLE_RING); // queued task output precedes the report
    fault_serial_hex("Fatal kernel interrupt vector=0x", vector);
    fault_serial_hex(" RIP=0x", rip);
    fault_serial_hex(" CS=0x", cs);
    fault_serial_hex(" error=0x", error);
    if (vector == 14)
        fault_serial_hex(" CR2=0x", cr2);
    fault_serial_hex(" RSP=0x", rsp);
    fault_serial_write("\r\n");
    if (!(cs & 3))
        fault_scan_stack(rsp);
}

uint64_t acpi_random_word(uint64_t address)
{
    for (unsigned attempt = 0; attempt < 10; ++attempt) {
        uint64_t value;
        unsigned char ready;
        __asm__ volatile("rdrand %0; setc %1" : "=r"(value), "=qm"(ready) : : "cc");
        if (ready) {
            *(uint64_t *)address = value;
            return 1;
        }
    }
    return 0;
}

uint64_t acpi_read_tsc(void)
{
    uint32_t low, high;
    __asm__ volatile("rdtsc" : "=a"(low), "=d"(high));
    return low | ((uint64_t)high << 32);
}

/* virtio-blk requests. ASL sets the device up (VBIN) and hands over the
   virtqueue and a pool of pages; this driver keeps several requests in
   flight and never makes the scheduler lock wait for the host.

   Writes and FLUSH barriers go through one FIFO with at most one request
   in flight, so the device sees them in program order, as when every
   request was synchronous: ext4 metadata ordering still holds, but the
   writer returns once its page is copied. Reads run beside the writes. A
   read of a block with a queued write is served from the newest queued
   copy, and a write marks older in-flight reads of its block stale.

   Reads from syscalls that can restart complete asynchronously: the task
   parks on the ASL disk wait list and retries when blk_events is set.
   Completions arrive by MSI-X (vector 0x28, handled through TACK) and are
   also polled by CPUs leaving the scheduler. Every function that touches
   blk takes blk_lock_word, which nests inside the scheduler lock. */
#define BLK_SLOTS_MAX 8
#define BLK_POOL 2048 // pages: read buffers first, then write buffers
#define BLK_READ_BUFS 64
#define BLK_WRING 8192
#define BLK_FLUSH_ENTRY UINT32_C(0xFFFFFFFF)
#define BLK_HEADERS 0xD00 // per-slot request header and status, in the descriptor page
#define BLK_TIMEOUT_CYCLES (UINT64_C(30) * 5000000000) // 30 s at up to 5 GHz

enum { BLK_FREE, BLK_QUEUED, BLK_FLIGHT, BLK_DONE };
enum { SLOT_FREE, SLOT_READ, SLOT_WRITE, SLOT_FLUSH };

struct blk_buf {
    uint64_t phys, lba, stamp;
    uint8_t state, stale, error, small;
};

static struct {
    uint64_t vque, vque_phys, capacity;
    uint16_t iobase, avail_idx, used_seen;
    uint32_t qsize, slots, msix, has_flush, dead, write_error;
    uint32_t inflight, reads_inflight, write_inflight;
    uint8_t slot_kind[BLK_SLOTS_MAX];
    uint32_t slot_buf[BLK_SLOTS_MAX];
    uint64_t slot_start[BLK_SLOTS_MAX];
    uint32_t wring[BLK_WRING];
    uint32_t whead, wtail; // free running; queued writes are [wtail, whead)
    uint64_t barrier_queued, barrier_done;
    uint32_t writes_since_barrier;
    uint32_t nbuf, nread, wfree_top;
    uint32_t reads_unsignaled; // completed reads not yet announced by blk_events
    uint32_t wfree[BLK_POOL];
    struct blk_buf buf[BLK_POOL];
} blk;
static volatile uint32_t blk_ready;
static uint32_t blk_lock_word;
static uint32_t blk_events;

static void blk_lock(void)
{
    while (__atomic_exchange_n(&blk_lock_word, 1, __ATOMIC_ACQUIRE))
        while (__atomic_load_n(&blk_lock_word, __ATOMIC_RELAXED))
            __asm__ volatile("pause" ::: "memory");
}

static bool blk_trylock(void)
{
    return !__atomic_load_n(&blk_lock_word, __ATOMIC_RELAXED) &&
           !__atomic_exchange_n(&blk_lock_word, 1, __ATOMIC_ACQUIRE);
}

static void blk_unlock(void)
{
    __atomic_store_n(&blk_lock_word, 0, __ATOMIC_RELEASE);
}

static uint8_t *blk_page(const struct blk_buf *b)
{
    return (uint8_t *)(b->phys + direct_map_offset);
}

static void blk_desc(unsigned index, uint64_t address, uint32_t length, uint16_t flags,
                     uint16_t next)
{
    volatile uint8_t *d = (volatile uint8_t *)(blk.vque + index * 16);
    *(volatile uint64_t *)d = address;
    *(volatile uint32_t *)(d + 8) = length;
    *(volatile uint16_t *)(d + 12) = flags;
    *(volatile uint16_t *)(d + 14) = next;
}

static int blk_free_slot(void)
{
    for (unsigned i = 0; i < blk.slots; i++)
        if (blk.slot_kind[i] == SLOT_FREE)
            return (int)i;
    return -1;
}

// Publish one request: header, optional data page, status.
static void blk_issue(unsigned slot, uint8_t kind, uint32_t type, uint64_t lba,
                      uint64_t data, uint32_t length, uint32_t buf)
{
    uint64_t header = blk.vque + BLK_HEADERS + slot * 32;
    uint64_t header_phys = blk.vque_phys + BLK_HEADERS + slot * 32;
    *(volatile uint32_t *)header = type;
    *(volatile uint32_t *)(header + 4) = 0;
    *(volatile uint64_t *)(header + 8) = lba;
    *(volatile uint8_t *)(header + 16) = 0xFF;
    unsigned d = slot * 3;
    if (length) {
        blk_desc(d, header_phys, 16, 1, (uint16_t)(d + 1));
        blk_desc(d + 1, data, length, (uint16_t)(type == 0 ? 3 : 1), (uint16_t)(d + 2));
    } else {
        blk_desc(d, header_phys, 16, 1, (uint16_t)(d + 2));
    }
    blk_desc(d + 2, header_phys + 16, 1, 2, 0);
    volatile uint16_t *avail = (volatile uint16_t *)(blk.vque + blk.qsize * 16);
    avail[2 + blk.avail_idx % blk.qsize] = (uint16_t)d;
    __atomic_thread_fence(__ATOMIC_SEQ_CST);
    blk.avail_idx++;
    avail[1] = blk.avail_idx;
    blk.slot_kind[slot] = kind;
    blk.slot_buf[slot] = buf;
    blk.slot_start[slot] = profile_tsc();
    blk.inflight++;
}

// Start what the free slots allow. One slot is kept for the write lane.
static void blk_kick(void)
{
    bool issued = false;
    if (blk.dead)
        return;
    while (!blk.write_inflight && blk.wtail != blk.whead) {
        uint32_t entry = blk.wring[blk.wtail % BLK_WRING];
        if (entry == BLK_FLUSH_ENTRY && !blk.has_flush) {
            // Without FLUSH the barrier only orders: it is done when reached.
            blk.wtail++;
            blk.barrier_done++;
            __atomic_store_n(&blk_events, 1, __ATOMIC_RELEASE);
            continue;
        }
        int slot = blk_free_slot();
        if (slot < 0)
            break;
        if (entry == BLK_FLUSH_ENTRY) {
            blk_issue((unsigned)slot, SLOT_FLUSH, 4, 0, 0, 0, entry);
        } else {
            struct blk_buf *b = &blk.buf[entry];
            b->state = BLK_FLIGHT;
            blk_issue((unsigned)slot, SLOT_WRITE, 1, b->lba, b->phys, 4096, entry);
        }
        blk.write_inflight = 1;
        issued = true;
    }
    for (uint32_t i = 0; i < blk.nread && blk.reads_inflight + 1 < blk.slots; i++) {
        struct blk_buf *b = &blk.buf[i];
        if (b->state != BLK_QUEUED)
            continue;
        int slot = blk_free_slot();
        if (slot < 0)
            break;
        b->state = BLK_FLIGHT;
        blk_issue((unsigned)slot, SLOT_READ, 0, b->lba, b->phys, b->small ? 512 : 4096, i);
        blk.reads_inflight++;
        issued = true;
    }
    if (issued)
        __asm__ volatile("outw %0, %1" : : "a"((uint16_t)0), "Nd"((uint16_t)(blk.iobase + 16)) : "memory");
}

static void blk_complete(unsigned slot, bool ok)
{
    uint8_t kind = blk.slot_kind[slot];
    uint32_t index = blk.slot_buf[slot];
    blk.slot_kind[slot] = SLOT_FREE;
    blk.inflight--;
    if (kind == SLOT_READ) {
        struct blk_buf *b = &blk.buf[index];
        blk.reads_inflight--;
        if (b->stale) {
            b->state = BLK_FREE;
        } else {
            b->state = BLK_DONE;
            b->error = !ok;
            b->stamp = profile_tsc();
        }
        // blk_poll_locked announces reads in batches; see blk_signal_reads.
        blk.reads_unsignaled++;
        return;
    } else {
        if (!ok)
            blk.write_error = 1;
        if (kind == SLOT_WRITE) {
            blk.buf[index].state = BLK_FREE;
            blk.wfree[blk.wfree_top++] = index;
        } else {
            blk.barrier_done++;
        }
        blk.write_inflight = 0;
        blk.wtail++;
    }
    __atomic_store_n(&blk_events, 1, __ATOMIC_RELEASE);
}

// The host stopped answering: fail everything and stop using the device.
static void blk_fail_all(void)
{
    blk.dead = 1;
    blk.write_error = 1;
    __asm__ volatile("outb %0, %1" : : "a"((uint8_t)0), "Nd"((uint16_t)(blk.iobase + 18)) : "memory");
    for (unsigned i = 0; i < blk.slots; i++)
        if (blk.slot_kind[i] != SLOT_FREE)
            blk_complete(i, false);
    for (uint32_t i = 0; i < blk.nread; i++)
        if (blk.buf[i].state == BLK_QUEUED) {
            blk.buf[i].state = BLK_DONE;
            blk.buf[i].error = 1;
        }
    while (blk.wtail != blk.whead) {
        uint32_t entry = blk.wring[blk.wtail++ % BLK_WRING];
        if (entry != BLK_FLUSH_ENTRY) {
            blk.buf[entry].state = BLK_FREE;
            blk.wfree[blk.wfree_top++] = entry;
        }
    }
    blk.barrier_done = blk.barrier_queued;
    blk.reads_unsignaled = 0;
    __atomic_store_n(&blk_events, 1, __ATOMIC_RELEASE);
}

/* A syscall that deferred reads restarts from the start of its range, and a
   large mmap or read queues up to BLK_READ_BUFS pages at a time. Waking it on
   every completion made it rescan the whole range under the scheduler lock
   once per page: a 150 MB file mapping took minutes and starved every CPU.
   So completed reads wake waiters only once no read is queued or in flight,
   or once half the read buffers are waiting to be claimed. */
static void blk_signal_reads(void)
{
    if (!blk.reads_unsignaled)
        return;
    bool pending = blk.reads_inflight != 0;
    for (uint32_t i = 0; i < blk.nread && !pending; i++)
        pending = blk.buf[i].state == BLK_QUEUED;
    if (pending && blk.reads_unsignaled < BLK_READ_BUFS / 2)
        return;
    blk.reads_unsignaled = 0;
    __atomic_store_n(&blk_events, 1, __ATOMIC_RELEASE);
}

static bool blk_poll_locked(void)
{
    bool progress = false;
    volatile uint16_t *used = (volatile uint16_t *)(blk.vque + PAGE_SIZE);
    while (blk.used_seen != used[1]) {
        __atomic_thread_fence(__ATOMIC_ACQUIRE);
        volatile uint32_t *elem =
            (volatile uint32_t *)(blk.vque + PAGE_SIZE + 4 + (blk.used_seen % blk.qsize) * 8);
        uint32_t slot = elem[0] / 3;
        blk.used_seen++;
        if (slot >= blk.slots || blk.slot_kind[slot] == SLOT_FREE)
            continue;
        uint8_t status = *(volatile uint8_t *)(blk.vque + BLK_HEADERS + slot * 32 + 16);
        blk_complete(slot, status == 0);
        progress = true;
    }
    if (progress) {
        if (!blk.msix) {
            uint8_t isr; // deassert INTx
            __asm__ volatile("inb %1, %0" : "=a"(isr) : "Nd"((uint16_t)(blk.iobase + 19)));
            (void)isr;
        }
        blk_kick();
        blk_signal_reads();
    } else if (blk.inflight) {
        uint64_t now = profile_tsc();
        for (unsigned i = 0; i < blk.slots; i++)
            if (blk.slot_kind[i] != SLOT_FREE && now - blk.slot_start[i] > BLK_TIMEOUT_CYCLES) {
                blk_fail_all();
                return true;
            }
    }
    return progress;
}

// Called without the scheduler lock by CPUs leaving it or idling.
static bool blk_poll_try(void)
{
    if (!blk_ready || !__atomic_load_n(&blk.inflight, __ATOMIC_RELAXED) || !blk_trylock())
        return false;
    bool progress = blk_poll_locked();
    blk_unlock();
    return progress;
}

uint64_t acpi_blk_init(uint64_t vque, uint64_t config, uint64_t iobase, uint64_t capacity)
{
    blk_ready = 0;
    blk.vque = vque;
    blk.vque_phys = vque - direct_map_offset;
    blk.qsize = (uint32_t)(config & 0xFFFF);
    blk.msix = (config >> 16) & 1;
    blk.has_flush = (config >> 17) & 1;
    blk.iobase = (uint16_t)iobase;
    blk.capacity = capacity;
    blk.slots = blk.qsize / 3;
    if (blk.slots > BLK_SLOTS_MAX)
        blk.slots = BLK_SLOTS_MAX;
    blk.avail_idx = blk.used_seen = 0;
    return blk.slots >= 2;
}

// Hand page Arg0 (physical) to the driver. The first BLK_READ_BUFS become
// read buffers. Requests start once there is a write buffer too.
uint64_t acpi_blk_pool_add(uint64_t phys)
{
    if (blk.nbuf >= BLK_POOL || blk.slots < 2)
        return 0;
    uint32_t index = blk.nbuf++;
    blk.buf[index].phys = phys;
    blk.buf[index].state = BLK_FREE;
    if (index < BLK_READ_BUFS)
        blk.nread = index + 1;
    else
        blk.wfree[blk.wfree_top++] = index;
    if (blk.wfree_top)
        blk_ready = 1;
    return 1;
}

#define BLK_CLAIM_CYCLES UINT64_C(5000000000) // about a second

/* A free read buffer, else a completed one nobody claimed. A deferred read
   leaves its data for the restarted syscall, so for those (Arg0) only a
   result unclaimed for about a second is recycled, unless no request is in
   flight to wake anybody. */
static int blk_alloc_read(bool async)
{
    int oldest = -1;
    for (uint32_t i = 0; i < blk.nread; i++) {
        if (blk.buf[i].state == BLK_FREE)
            return (int)i;
        if (blk.buf[i].state == BLK_DONE &&
            (oldest < 0 || blk.buf[i].stamp < blk.buf[oldest].stamp))
            oldest = (int)i;
    }
    if (oldest >= 0 && async && blk.reads_inflight &&
        profile_tsc() - blk.buf[oldest].stamp < BLK_CLAIM_CYCLES)
        return -1;
    return oldest;
}

/* Read the block at sector Arg0 into Arg1. Arg2 bit 0 allows deferring,
   bit 2 reads one sector instead of a page. Returns 1 when Arg1 holds the
   data, 2 when the read is pending (retry after blk_events), 0 on error. */
uint64_t acpi_blk_read(uint64_t lba, uint64_t dest, uint64_t flags)
{
    bool async = flags & 1, small = flags & 4;
    uint32_t length = small ? 512 : 4096;
    if (!blk_ready || lba >= blk.capacity || length / 512 > blk.capacity - lba)
        return 0;
    blk_lock();
    if (blk.dead) {
        blk_unlock();
        return 0;
    }
    if (!small) {
        for (uint32_t i = blk.whead; i != blk.wtail;) {
            uint32_t entry = blk.wring[--i % BLK_WRING];
            if (entry != BLK_FLUSH_ENTRY && blk.buf[entry].lba == lba) {
                __builtin_memcpy((void *)dest, blk_page(&blk.buf[entry]), 4096);
                blk_unlock();
                return 1;
            }
        }
    }
    int index = -1;
    for (uint32_t i = 0; i < blk.nread; i++) {
        struct blk_buf *b = &blk.buf[i];
        if (b->state != BLK_FREE && !b->stale && b->lba == lba && b->small == small) {
            index = (int)i;
            break;
        }
    }
    if (index < 0) {
        index = blk_alloc_read(async);
        while (index < 0) {
            if (async) {
                blk_unlock();
                return 2; // every buffer is in flight; their completions wake us
            }
            blk_poll_locked();
            if (blk.dead) {
                blk_unlock();
                return 0;
            }
            __asm__ volatile("pause" ::: "memory");
            index = blk_alloc_read(false);
        }
        struct blk_buf *b = &blk.buf[index];
        b->lba = lba;
        b->small = small;
        b->stale = 0;
        b->error = 0;
        b->state = BLK_QUEUED;
        blk_kick();
    }
    struct blk_buf *b = &blk.buf[index];
    if (async && b->state != BLK_DONE) {
        blk_unlock();
        return 2;
    }
    while (b->state != BLK_DONE) {
        if (!blk_poll_locked())
            __asm__ volatile("pause" ::: "memory");
    }
    uint64_t result = !b->error;
    if (result)
        __builtin_memcpy((void *)dest, blk_page(b), length);
    b->state = BLK_FREE;
    blk_unlock();
    return result;
}

// Queue a copy of the page at Arg1 for sector Arg0. Returns 0 once a write
// has failed or the device is gone.
uint64_t acpi_blk_write(uint64_t lba, uint64_t source)
{
    if (!blk_ready || lba >= blk.capacity || 8 > blk.capacity - lba)
        return 0;
    blk_lock();
    for (uint32_t i = 0; i < blk.nread; i++) {
        struct blk_buf *b = &blk.buf[i];
        if (b->state == BLK_FREE || b->lba != lba || b->small)
            continue;
        if (b->state == BLK_FLIGHT)
            b->stale = 1;
        else
            b->state = BLK_FREE;
    }
    while (!blk.wfree_top && !blk.dead) {
        if (!blk_poll_locked())
            __asm__ volatile("pause" ::: "memory");
    }
    if (blk.dead || blk.write_error) {
        blk_unlock();
        return 0;
    }
    uint32_t index = blk.wfree[--blk.wfree_top];
    struct blk_buf *b = &blk.buf[index];
    __builtin_memcpy(blk_page(b), (const void *)source, 4096);
    b->lba = lba;
    b->state = BLK_QUEUED;
    blk.wring[blk.whead++ % BLK_WRING] = index;
    blk.writes_since_barrier = 1;
    blk_kick();
    blk_unlock();
    return 1;
}

// Queue a FLUSH after the writes queued so far. Returns 0 after an error.
uint64_t acpi_blk_flush(void)
{
    if (!blk_ready)
        return 0;
    blk_lock();
    uint64_t ok = !blk.dead && !blk.write_error;
    if (ok && blk.writes_since_barrier) {
        blk.wring[blk.whead++ % BLK_WRING] = BLK_FLUSH_ENTRY;
        blk.barrier_queued++;
        blk.writes_since_barrier = 0;
        blk_kick();
    }
    blk_unlock();
    return ok;
}

// The barrier a caller of acpi_blk_flush must wait for.
uint64_t acpi_blk_flush_seq(void)
{
    blk_lock();
    uint64_t seq = blk.barrier_queued;
    blk_unlock();
    return seq;
}

// 1 when barrier Arg0 is on the disk, 0 while pending, 2 after an error.
uint64_t acpi_blk_flush_done(uint64_t seq)
{
    blk_lock();
    uint64_t result = blk.write_error ? 2 : blk.barrier_done >= seq;
    blk_unlock();
    return result;
}

// Nonzero once since the last call when a request has completed.
uint64_t acpi_blk_events(void)
{
    return __atomic_exchange_n(&blk_events, 0, __ATOMIC_ACQ_REL);
}

uint64_t acpi_blk_poll(void)
{
    if (blk_ready) {
        blk_lock();
        blk_poll_locked();
        blk_unlock();
    }
    return 0;
}

/* Wait for an interrupt when no task is currently running. */
uint64_t acpi_wait_irq(uint64_t cycles)
{
    struct acpi_cpu_local *local = current_cpu();
    if (!local) return 0;
    if (local->held_locks)
        lock_order_report("idle", 0, local->held_locks,
                          (uint64_t)__builtin_return_address(0));
    local->irq_pending = 0;
    if (!cycles && blk_ready && !blk.msix && __atomic_load_n(&blk.inflight, __ATOMIC_RELAXED)) {
        // No disk interrupt: poll the device until it or an interrupt has news.
        __asm__ volatile("sti" : : : "memory");
        while (!local->irq_pending && !blk_poll_try())
            __asm__ volatile("pause");
        __asm__ volatile("cli" : : : "memory");
    } else if (cycles) {
        uint64_t start = acpi_read_tsc();
        __asm__ volatile("sti" : : : "memory");
        while (!local->irq_pending && acpi_read_tsc() - start < cycles)
            __asm__ volatile("pause");
        __asm__ volatile("cli" : : : "memory");
    } else {
        __asm__ volatile("sti; hlt; cli" : : : "memory");
    }
    return local->irq_pending;
}

uint64_t acpi_smp_initialize(uint64_t gdt, uint64_t idt, uint64_t tss,
                             uint64_t syscall_entry)
{
    return acpi_smp_init(gdt, idt, tss, syscall_entry);
}

static int32_t region_access(void *userdata, const char *path, uint8_t space,
                           uint64_t address, uint8_t width, bool write, uint64_t *value)
{
    (void)userdata;
    (void)path;
    if (space == 0 && width == 8 && !(address & 7)) {
        volatile uint64_t *word = (volatile uint64_t *)address;
        if (write)
            *word = *value;
        else
            *value = *word;
        return AML_OK;
    }
    if (space == 1 && width == 2 && (address == 0x1CE || address == 0x1CF)) {
        uint16_t word;
        if (write) {
            if (address == 0x1CF)
                __asm__ volatile("sfence" : : : "memory");
            __asm__ volatile("outw %0, %1" : : "a"((uint16_t)*value), "Nd"((uint16_t)address) : "memory");
        } else {
            __asm__ volatile("inw %1, %0" : "=a"(word) : "Nd"((uint16_t)address));
            *value = word;
        }
        return AML_OK;
    }
    if (space == 1 && width == 4 && (address == 0xCF8 || address == 0xCFC)) {
        uint32_t word;
        if (write)
            __asm__ volatile("outl %0, %1" : : "a"((uint32_t)*value), "Nd"((uint16_t)address));
        else {
            __asm__ volatile("inl %1, %0" : "=a"(word) : "Nd"((uint16_t)address));
            *value = word;
        }
        return AML_OK;
    }
    if (space != 1 || width != 1 ||
        !((address >= 0x3F8 && address <= 0x3FF) ||
          address == 0x40 || address == 0x43 ||
          address == 0x60 || address == 0x64 ||
          address == 0x21 || address == 0xA1 ||
          address == 0x70 || address == 0x71))
        return AML_INVALID_ARGUMENT;

    uint16_t port = (uint16_t)address;
    uint8_t byte;
    if (write) {
        byte = (uint8_t)*value;
        __asm__ volatile("outb %0, %1" : : "a"(byte), "Nd"(port));
    } else {
        __asm__ volatile("inb %1, %0" : "=a"(byte) : "Nd"(port));
        *value = byte;
    }
    return AML_OK;
}

_Noreturn void _start(void)
{
    if (base_revision[2] == 0) {
        const struct rsdp_response *rsdp = rsdp_request.response;
        const struct hhdm_response *hhdm = hhdm_request.response;
        uint64_t rsdp_physical = 0;
        if (hhdm) {
            direct_map_offset = hhdm->offset;
            boot_memory_map = memory_map_request.response;
            if (rsdp && (uintptr_t)rsdp->address > direct_map_offset)
                rsdp_physical = (uintptr_t)rsdp->address - direct_map_offset;
        }
        select_framebuffer();
        const aml_host host = {.region_access = region_access};
        aml_context *ctx = aml_context_create_with_host(&host);
        uint64_t result;
        if (ctx) {
            kernel_context = ctx;
            const struct module_file *module = boot_module();
            /* Keep this order in sync with the ASL KERN boot handoff. */
            const uint64_t boot_addresses[] = {
                direct_map_offset,
                (uintptr_t)acpi_vector_entries,
                (uintptr_t)acpi_syscall_entry,
                (uintptr_t)acpi_task_exit,
                (uintptr_t)acpi_task_test,
                (uintptr_t)acpi_smp_test_worker,
            };
            aml_KERN(ctx, &result, rsdp_physical, (uintptr_t)acpi_initramfs_start,
                     (uintptr_t)acpi_initramfs_end - (uintptr_t)acpi_initramfs_start,
                     (uintptr_t)boot_module_name(module),
                     module ? (uintptr_t)module->command : 0,
                     (uintptr_t)boot_addresses);
        }
    }
    for (;;)
        __asm__ volatile("cli; hlt");
}
