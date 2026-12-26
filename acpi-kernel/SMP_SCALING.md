# SMP scaling: retiring the big scheduler lock

## Problem

`scheduler_locked` (`kernel/boot.c`) is a big kernel lock. `SSTP` drops it
only around `XRUN` (ring 3) and `XWAI` (idle). Every syscall (`SYSC`), every
user page fault (`UFLT`), and all interrupt follow-up (`TACK`: input, network
receive, poll wakeups, BSP timer housekeeping) run with it held. Waiters spin
with interrupts off. With `-smp 6`, kernel-side work is serialized onto one
CPU at a time, and a host-preempted lock holder stalls every vCPU.

The obstacle is not only ASL data: the AML runtime itself was single-threaded.
One allocation list per context, method-scoped resets that unwind that list
LIFO, and a collector that marks only namespace slots all assumed one thread
of ASL execution.

## Steps

1. **Per-CPU AML execution contexts — done.**
   The generated context now reaches the namespace through a `slots` pointer
   (loaded once per method in the entry block). `aml_context_fork` creates a
   context with its own budget, sync level, held mutexes, allocation list and
   collection shortcut over the shared namespace. Each AP runs `SSTP` on its
   own fork; the BSP keeps the boot context. The collector uses epoch marks,
   so marks left on another context's allocations cannot hide live children.
   Behavior is unchanged while the lock is still held around all ASL.
2. **Collection protocol for unlocked ASL — done.**
   `src/objects.c` holds the gate (`unlocked_running`, `collection_pending`,
   `collection_skips`); `runtime.h` exports `aml_unlocked_enter`,
   `aml_unlocked_leave` and `aml_collection_skips` (in `OPT_PUBLIC_API`).
   ASL reaches them through `XUEN`/`XULV` (`acpi_unlocked_enter`/`_leave`
   wrappers in `boot.c`). Pattern:
   `If (XUEN ()) { ...; XULV () } Else { XSLK () ...; XSUL () }`.
   - Enter fails while a collection is pending; otherwise it increments the
     count and rechecks (seq_cst on both sides, Dekker-style), so either the
     collector sees the region or the region sees the flag.
   - `aml_objects_collect` (lock held) sets pending; if regions are running
     it counts a skip and returns with pending still set, so new regions
     take the locked path. Its `collected_head` still differs, so it
     retries on the next collecting entry. A completed sweep, or an
     incomplete mark that freed nothing, clears pending. It never waits for
     the count to drain: regions may need the lock briefly (step 6).
   - Skips appear as `gc_skips` on the KPROF lock line (`XLKP (0x105)`,
     read-and-clear like the others).
   - Invariant, kept: only integers may be live in ASL frames across any
     unlock (`XSUL` around `XRUN`/`XWAI`, `XFBX`, KERN's unlocked loops),
     so parked frames need no deferred free. Unlocked ASL that only touches
     integer names and allocates nothing (KERN, SHLL polling) needs no
     gate; anything else must run inside `XUEN`/`XULV`.
   - Regions must be short and never block. They delay the livepatch
     rendezvous as a lock holder does (IF=0), so the step 3 lock spin must
     poll `rendezvous_join` too.
   - No ASL uses the gate yet; step 5 is its first user.
3. **Subsystem lock primitive — done.**
   Deviation from the outline: the lock words live in a native table in
   `boot.c` (`subsystem_locks[16]`), named from ASL by constant ID, instead
   of in rooted AML buffers via `XADR`. That avoids proving buffer
   alignment and rooting, and lets one per-CPU bitmask enforce the order.
   - `XSBL (Id)` / `XSBU (Id)` (`acpi_subsystem_lock`/`_unlock`). Each
     word is test-and-set (same rationale as the scheduler lock) holding
     owner CPU + 1. Waiters spin with IF=0 and poll `rendezvous_join`.
   - Order: scheduler lock first, then subsystem locks in increasing ID.
     `struct acpi_cpu_local.held_locks` (appended; no GS ABI change)
     tracks held IDs. `LOCKORDER` lines on serial (first 16) report:
     `order` (taking an ID ≤ a held one, including recursion),
     `scheduler` (`scheduler_acquire` with any held), `idle` (`XWAI` with
     any held), `not-owner` (release by a non-owner; ignored), `bad-id`.
     Other violations still proceed, so a resulting deadlock shows its cause.
     Ring-3 entry with a lock held is not checked (`acpi_run_task` is
     assembly); never `XRUN` while holding one.
   - KPROF lock line: `sub_spin_us` (`XLKP (0x106)`) and `order_errs`
     (`XLKP (0x107)`).
   - Verified with a temporary boot test (correct nesting silent; an order
     violation and a non-owner release each reported once), then removed.
   - ID allocation: assign IDs in `kernel.asl` where each subsystem defines
     its lock, lowest for the outermost. Step 4 takes the first.
4. **Physical page allocator under its own lock — done.**
   The whole allocator is native in `boot.c` under `frontier_lock`, a leaf
   lock (order: scheduler, subsystem locks, heap lock, frontier lock); it
   was not given a subsystem ID because it never calls back into ASL.
   - `XPAL` (`acpi_page_alloc`): free list first, then the bottom frontier.
     `XPFR` (`acpi_page_free`): push on the free list. `PALC`/`PDEL` are
     one-line wrappers, so the ASL names `PFRE`/`PUSE` are gone.
   - `XPUS` (`acpi_pages_used`) counts pages the ASL holds; `XPBM` (PCON's
     contiguous takes) counts its pages too. `PAVL` = `PTOT - XPUS - XHPG`.
   - The kernel heap grows from the top of the same frontier (`XHPG`).
   - `XPBX` (VRTX self-test) blocks the frontier and hides the free list,
     restoring it behind any pages freed while blocked.
   - Freed pages still never return to the frontier or the heap.
   - Verified: page self-tests in check/check-uefi, `mmap-lazy-threads`,
     `tlb-shootdown`, `munmap-split` at `-smp 6`.
5. **Unlocked anonymous page faults.** Split in two.
   - **5a. Zeroing off the lock — done.** Most of a demand fault's lock
     hold was clearing memory: the page, fault-around's up to 15 more
     (`UFAR`, 64 KiB blocks) and any new page tables. `boot.c` keeps a
     per-CPU stash of 20 zeroed pages (`XZFL` fills it, `XZPG` takes one or
     allocates and clears). `SSTP` calls `XZFL` after a `PFEV` exit, before
     `XSLK`; `UFLT`, `UFAR` and `VPTE` take pages with `XZPG`. No lock: IF=0
     keeps each stash to its own CPU. Stashed pages are free memory, so
     `XPUS` excludes them (the leak tests compare free memory). `XZPG`
     ignores the stash while `XPBX` blocks allocation (VRTX).
     `acpi_clear_page` is `rep stosq`.
   - **5b. Unlocked fault path — done.** `SSTP` resolves a demand fault
     on a lazy anonymous range with `UFFT` between `XRUN` and `XSLK`, inside
     `XUEN`/`XULV` and the mm lock, then runs the task again without ever
     taking the scheduler lock. It falls back to the locked `UFLT` for stack
     pages (`USPG` updates stack accounting), addresses with no lazy range,
     PROT_NONE, exhaustion, a killed task (`TSKX`) or a pending collection.
     - **mm lock:** subsystem lock 0 (`MMLK`), global for now (per address
       space later if `sub_spin_us` shows contention). Wrappers take it
       around `UFLT`, `USPG`, `SYMM`, `UPRT`, `SYMU`, `SYMA`, `SYMR`, `UCLN`
       and `MFMP`; every other user-mapping mutator runs inside one of them.
       `XSBN` (nested acquire) lets `UFLT` reached through `UPHY` from a
       wrapped syscall skip it. Exec into a fresh root, teardown of a
       group's last member and vfork's hand-back are not wrapped: no other
       thread can run in that address space (execve waits for siblings;
       `TGOT`). The audit and rules are in the comment above `MMLK`.
     - **Why readers need nothing:** `UFFT` only adds entries. Removing
       and rewriting happen under the mm lock and the scheduler lock, so a
       locked reader (`UPHY`, `UNXW`, signal delivery) never sees a
       concurrent removal.
     - **No shared names written:** `UFFT` repeats `UREC`'s skip-list
       walk read-only (`USPR` stores into `USKU`); `UFAR` finds its leaf
       table through `UPTE` instead of `ULTB` (which writes `ULSK`).
     - **Shootdowns:** a CPU leaving user mode zeroes `user_cr3`, so
       `acpi_tlb_shootdown` never waits on a CPU in `UFFT`; spinning on the
       mm lock with IF=0 is safe. The spin polls `rendezvous_join`.
     - **UKRN** is not rerun: the run's frame and stacks were mapped when
       it started, and `UFFT` itself only uses the direct map.
     - KPROF lock line: `fast_faults` (`XLKP (0x108)`).
     - Verified: check/check-uefi; 13 guest tests at `-smp 6`; new
       `jdk-tests/fault-race` (4 faulting threads verify their pages while a
       mapper thread mmaps, madvises, mprotects and munmaps, and the main
       thread unmaps and remaps the shared region) passed 3 runs; the
       desktop boot resolved 2000 faults unlocked with no `LOCKORDER`.
     - Copy-on-write is not part of this step: fork copies eagerly. Plan:
       `acpi-kernel/COW.md`.
6. **Wakeups from unlocked code — done.** Refined from the outline: a
   waker without the scheduler lock never takes it itself (it may hold a
   subsystem lock, which must not be held while taking the scheduler lock);
   it records the wakeup, and the CPU applies it at its next `XSLK`.
   - **Readiness marks** are native atomics in `boot.c`: `XWKA` (was
     `SKCH = One`, 20 sites) and `XWKB` (was `SKCB |=`, in `SKCG`). `SKNT`
     takes them with `XWKT` (exchange). No lost wakeup: the producer marks
     after its change; a waiter tests and enqueues itself (`SKBK`) in one
     hold of the scheduler lock; `SKNT` needs that lock.
   - **Deferred run queue:** `XWKQ (Task)` (per CPU, 64 entries; returns 0
     when full, then the caller must wake under the lock) for a task the
     caller removed from its wait structure, exactly once. `WKFL` drains it
     with `SQAP`.
   - **Flush points:** `SSTP` entry runs `WKFL`; after each `XSLK` in its
     run loop, `XWKP` (bit 0 marks, bit 1 this CPU's queue) triggers `WKFL`
     and `SKNT`. Rule for step 7: an unlocked region that wakes anything
     must reach `XSLK` next (break out of the unlocked loop).
   - Verified: socket, pipe, poll, epoll, eventfd and tty tests at
     `-smp 6`; the desktop. The queue was verified by temporarily routing
     every futex wake (`FXWK`) through `XWKQ` (fault-race, threads, Java,
     signal tests pass), then reverted; step 7 is its first real user.
7. **Unlocked syscalls, by class.** Per-task syscalls first (ids, signals
   mask, `clock_gettime` fallback, `sched_yield`), then pipes and unix
   sockets (Xorg traffic), then `futex`, `mmap`/`munmap`, `epoll`/`poll`,
   then VFS reads under a cache lock.
8. **Interrupt follow-up off the lock.** Move BSP timer housekeeping and
   `PWAK` rechecks out from under the scheduler lock.

Steps 4–8 are outlines; refine each one when it starts.

## Verification

`make -C acpi-kernel -j2 check check-uefi`, `cargo clippy --locked -- -D warnings`,
the X.Org desktop for perceived latency, and the `KPROF` lock line
(`held_us`, `spin_us`, `maxhold_us`) once unlocked paths exist.

`cargo test --locked` has one pre-existing failure,
`llvm::tests::manifest_intrinsics_lower_inline` (debug assertion "analysis
proved an integer store"); it fails identically at a clean HEAD.
