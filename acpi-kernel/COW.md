# Copy-on-write fork (plan)

Status: not started. Planned 2026-12-20, after SMP_SCALING.md step 5b.

## Problem

`fork` (`UCLN`) copies every present private page of the parent at once,
under the scheduler lock and the mm lock. Most forks exec almost at once
(bash running a command, `sh -c` from conky and dwm, Firefox's helpers), so
the copy is thrown away. A fork of a large process stalls every CPU waiting
for either lock while it runs, and briefly doubles its memory use.

## Design

### Page reference counts

There is no per-page structure today; a user page belongs to exactly one
leaf (or to its memfd). CoW needs a count of the leaves that map each
private page.

- A native table in `boot.c`: one `uint16_t` per physical page frame up
  to the highest usable address (8 GiB of RAM is 2 Mi frames, so 4 MiB),
  taken from the kernel heap at boot. Zero and one both mean "not shared",
  so pages that never pass through fork pay nothing.
- `XPRF (Page, Delta)` adjusts the count atomically and returns the new
  value. `XPPT (Page)` ("put") drops one reference and frees the page
  (`acpi_page_free`) when none are left.
- A count that would overflow 65535 makes fork copy that page instead.

### Leaf encoding

- A shared private page has `WRIT` clear and a new software bit set:
  `UCOW` = bit 11 (0x800, unused in leaves today; `VOWN` is bit 9 and
  `UANO` bit 10).
- Whether the page may be written at all stays in the range record (+24
  leaf flags, +56 lazy protection). The fault handler checks the record
  before breaking the share, so `mprotect` keeps its meaning.
- `UPRT` must not set `WRIT` on a `UCOW` leaf: it leaves the leaf
  read-only and keeps `UCOW`. Removing write permission clears `WRIT` as
  today.

### Fork (`UCLN`)

For each present private leaf that is not a memfd page:

- **Writable** (`WRIT` set): clear `WRIT` and set `UCOW` in the parent's
  leaf, copy that leaf to the child, and add one reference.
- **Already shared** (`UCOW` set): copy the leaf and add one reference.
- **Read-only, not shared**: share it the same way with `UCOW` clear; no
  write can break it unless `mprotect` adds write permission, and then the
  `UCOW` logic applies (see below).

Then one `XTLB` of the parent's root, because other threads of the parent
may hold writable translations. The stack reservation (`USTP - USSZ` up to
`USTP`) is shared the same way. Shared (memfd) leaves keep today's
behaviour.

This also removes the full-memory copy from the mm lock hold. Fork then
holds the lock only while it walks the tables, about one qword store per
page instead of 4 KiB.

### Write faults

- `x86.S` sends user write faults on present pages (error code 7) to
  `UFEV` (0x81) today. Route error code 7 to `PFEV` (0x82) too, then
  check in ASL: a leaf without `UCOW` is a genuine protection fault, which
  becomes SIGSEGV as before.
- **Break the share** (in `UFFT` unlocked, and in `UFLT` locked):
  1. Look up the record. If it forbids writes, the fault is genuine.
  2. If the page's count is at most 1, set `WRIT` and clear `UCOW`. That
     is a permission upgrade, so no shootdown is needed: another CPU with
     the stale read-only entry faults once more and finds the leaf
     writable.
  3. Otherwise allocate a page, copy into it, install it writable without
     `UCOW`, then `XPPT` the old page. That replaces the frame, so
     `XTLB` the root: another thread could still be reading through the
     old translation after this thread has written the new page.
     `acpi_tlb_shootdown` without the scheduler lock is safe (see
     SMP_SCALING.md 5b), but its comment says the lock is held; update it.
- Kernel writes into user memory: `UPHY` with `WRIT` currently fails on a
  read-only leaf. It must break the share first when the leaf has `UCOW`
  and the record allows writes, or `read()` into a freshly forked buffer
  returns EFAULT.

### Every place that frees a user page

All must use `XPPT` for private pages instead of `PDEL`: `UDEL`/`VRMV`
with its free flag (munmap, `MAP_FIXED` replacement), `UCLR` (madvise
`MADV_DONTNEED` and munmap of partial ranges), `UFTB` (teardown), `SYMR`
(mremap moves leaves: it moves the reference, it does not drop it), exec's
old-root release, and the error paths in `UCLN` itself. Audit with
`grep -n "PDEL (Local.* & PMSK)"` plus every `VRMV` caller.

### Accounting

- `XPUS` counts allocations, so a shared page counts once: free memory
  stays accurate.
- procfs RSS (`/proc/<pid>/statm`, `status`) counts present leaves per
  process, which matches Linux (shared pages count in each process).

## Steps

1. Reference table and `XPRF`/`XPPT`; switch every user-page free to
   `XPPT` while counts are still all at most 1. No behaviour change; the
   leak tests (`mmap-lazy`, `munmap-split`, `madvise-mremap`) must stay
   green.
2. `UCOW` bit, `UPRT` rule, write-fault routing in `x86.S`, share-breaking
   in `UFLT` and `UPHY`, all still unreachable because fork copies.
3. Make `UCLN` share pages instead of copying them.
4. Break shares in `UFFT` without the scheduler lock.

## Tests

New `jdk-tests/fork-cow.c`:
- parent and child each write after fork and see only their own data;
- `read()` into a shared buffer in both (the `UPHY` path);
- `mprotect` read-only, then read-write, on a shared page;
- madvise and munmap of shared pages in one process, while the other still
  reads its copy;
- a grandchild (counts above 2) and fork in a loop with exits, checking
  free memory afterwards (no leak);
- a thread of the parent writing through a writable entry while another
  thread forks (the parent's `XTLB`).

Plus the existing fork users: `fault-race`, `vfork-*`, `tty-job-control`,
the bash boot check, and the desktop (`sh -c` from dwm and conky).
