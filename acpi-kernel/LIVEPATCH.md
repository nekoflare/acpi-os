# Livepatching: implementation request

Goal: a Claude session running **inside** the OS edits one ASL method, builds a
patch with the tools in the guest, and applies it to the running kernel without
a reboot. Implement this now.

"Confirmed" means observed by the in-guest session in the source, a build, or
the running system. Everything else is a proposal: change it if the code says
otherwise.

## Confirmed facts

- AMLAOT emits each method as
  `define internal { i32, i64 } @aml.impl.NAME(ptr %ctx, i32 %depth, i64 %arg0, ...)`.
- `%ctx` is `%aml.context`, which ends in `[733 x %aml.value]`. Names are slots
  in that array, so a new method body can use live state through `ctx` as long
  as the slot layout is identical.
- `opt` currently runs `internalize`, inlining and `globaldce`. 2203 functions
  in `linked.ll` become 630 in `kernel.elf`.
- `kernel/link.ld` maps `.text` R+X and discards `.note*`.
- `boot.c` has the scheduler lock (`XSLK`/`XSUL`) and a TLB shootdown (`XTLB`).
- The guest has `iasl`, `aac`, `opt`, `clang`, `ld.lld`, `llvm-link`, `make`
  and `python3`, but no cargo, rustc or `llvm-extract`.

## 1. Kernel build: `LIVEPATCH=1`

Off by default, on for the desktop image the in-guest session will use.

- Give patchable `aml.impl.*` functions `weak` linkage (not `weak_odr`) and keep
  them through `internalize`/`globaldce`. `noinline` alone is not enough: LLVM
  can still infer constant returns or attributes from the old body and optimize
  callers with them. Check the final IR and disassembly to confirm that calls
  stay direct and make no assumptions about the callee.
- Reserve a **single 5-byte NOP** at each patchable entry, so no CPU can have
  RIP in the middle of the bytes being replaced. Align entries to 16 bytes.
- Build with `-ffunction-sections -fdata-sections` so one method can be
  extracted from `aml.o`.
- Add a page-aligned patch arena of about 2 MiB in `link.ld`, in its own R+X
  segment, so it is within +/-2 GiB of `.text`.
- Embed a build ID in a section that is not discarded. It must cover the code
  and the slot layout.
- Have AMLAOT emit a slot map (index, full path, type) with `--emit-layout`.
- Not patchable: `aml_KERN`, `aml.initialize`, `aml_context_create_with_host`.
  `aml_SSTP` is long-running, so exclude it too unless re-entry is proven safe.
- Report the performance cost of the lost inlining.

## 2. Kernel interface

Root only (check euid 0), and absent when `LIVEPATCH=0`.

- `/proc/kallsyms`: standard `address type name` lines, aml.impl.* included.
- `/proc/livepatch`, read: build ID, arena base, next free address, bytes left,
  and for each patch its ID, name, methods and state.
- `/proc/livepatch`, write: one complete patch per `write()`, or the text
  command `revert <id>`. If procfs writes don't fit, use a private syscall and
  document it.

Patch blob, little-endian: magic, version, build ID, name, load address, code
size, method count, then (old entry, new entry) pairs, then the image.

Userspace links the image at the advertised next free address, so the kernel
does no relocation. Reject with a distinct errno and a console message if:
- the magic, version, build ID, sizes or bounds are wrong;
- the load address is not the current next free address;
- an old entry is not a known patchable method, or a new entry is outside the image.

## 3. Applying a patch

1. Validate everything before changing anything.
2. Holding the scheduler lock, copy the image into the arena through a writable
   alias. Never make `.text` or the arena writable and executable in one mapping.
3. Bring the other CPUs to a rendezvous with interrupts off. Model it on the TLB
   shootdown, and make sure a CPU spinning on the scheduler lock can't deadlock it.
4. Write the 5-byte `jmp rel32` at each old entry through the alias.
5. Execute a serializing instruction (such as CPUID) on every CPU, then release.
6. Log the patch to the console.

Leave old bodies and patch images in place permanently, since a task or
scheduler path may still return into them. Revert restores the NOP, or the
previous `jmp` if patches are stacked; allow reverting only the newest patch to
a method. Don't reuse arena space.

Audit first: list every path that can run ASL without the scheduler lock
(`XSUL` windows, the `aml_interrupt_BRKP` bridge, idle and early SMP paths) and
show that the rendezvous covers each one.

## 4. Guest tool: `livepatch`

Python or shell, using only tools already in the guest, and no cargo.

    livepatch build --src DIR -o fix.lp METHOD...
    livepatch apply fix.lp
    livepatch status
    livepatch revert ID

`build` should:
1. Compile the edited tree to `aml.o` with the same flags as the running kernel.
2. Refuse if the slot map differs from the running kernel's (names added,
   removed, reordered or resized), or if a patched method's argument count changed.
3. Compare against the baseline and warn about changed methods not on the
   command line. Changes to `boot.c` or `x86.S` are unsupported.
4. Extract the named methods and any read-only data they use. Resolve all other
   functions and all mutable data to the running kernel. Never duplicate mutable
   data. `ld.lld --just-symbols=kernel.elf` may be enough; local symbols need care.
5. Link at the next free address and fail on any undefined symbol.

Ship in the image, matching the running kernel exactly: `kernel.elf`, `aml.o`,
the slot map, the build flags, the kernel source, and an `aac` built from the
same AMLAOT revision. Suggested path: `/usr/lib/livepatch/`.

## 5. Known guest bugs: leave these unfixed for now

These two are the first livepatch targets, so please don't fix them in the
source yet. Both are in `SYIO` in `kernel/kernel.asl`. The livepatch tool has to
work around them.

- **FIONBIO (0x5421) on a pipe returns ENOTTY.** Only `INIC` (AF_INET) handles
  it. Rust's `Command::output()` panics as a result, so stock `aac` can't run
  clang in the guest. Workaround for the shipped `aac`: have `src/link.rs` run
  clang with `.status()` and inherited stderr, so it captures nothing. Please
  make that change.
- **TIOCGWINSZ (0x5413) succeeds on regular files**, so `isatty()` is true for
  them. `opt -o file` refuses to write bitcode without `-f`, so pass `-f`.
  `python3 script.py` also prints `>>>` prompts and broke on one script with
  indented blocks. `python3 -c` works.

## 6. Acceptance tests

Run in the guest under SMP, with the scheduler busy on all CPUs:

- Patch a method to change a visible result, confirm it, revert, confirm again.
- Stack two patches on one method and revert them in order.
- Apply and revert in a loop during a syscall-heavy load on every CPU.
- Rejected without side effects: wrong build ID, stale load address, truncated
  blob, unknown method, changed slot layout, non-root caller.
- Final demo: livepatch `SYIO` to fix both bugs above, then run
  `opt -o file` without `-f`. Leave the fix itself to the in-guest session.

Also run `make -C acpi-kernel -j2 check check-uefi` from the repository root,
with `LIVEPATCH` both off and on, and `cargo test --locked` for AMLAOT changes.
Keep the no-red-zone and no-SIMD rules from `AGENTS.md`. Document the finished
interface in `README.md`.

## 7. Report back

State what works, what was tested, any deviations from this file, and the exact
commands for the in-guest session to build and apply its first patch.
