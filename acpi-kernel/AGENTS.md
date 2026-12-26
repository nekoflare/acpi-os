# ACPI Kernel

These instructions apply to `acpi-kernel/`.

## Architecture

- Write kernel logic and drivers in `kernel/kernel.asl`. `KERN` is the entry point, and the COM1 driver uses a `SystemIO` operation region.
- Use Limine to boot the freestanding x86-64 ELF. Keep native glue focused on the boot handoff, runtime support, and CPU operations AML cannot express. `kernel/boot.c` provides the handoff and port I/O callback, `kernel/early-memory.c` provides the early allocation arena, and `kernel/x86.S` contains the descriptor-load and interrupt stubs.
- Preserve the no-red-zone and no-SIMD requirements for the entire kernel, including generated AML code and native glue. Keep the LLVM `noredzone` attribute and general-purpose-register-only code generation. Treat assembly at the interrupt boundary as part of this requirement.
- Add instruction lowering in `../src/llvm.rs` when ASL needs an x86 operation. Keep kernel intrinsics scoped to freestanding builds and preserve hosted AML behavior.

## Descriptor and Interrupt Invariants

- Build descriptor tables and their register operands in ASL. Keep buffers used as installed GDT or IDT storage rooted and at a stable address for as long as the CPU can access them. `XADR` exposes the backing address of an AML buffer.
- The IDT installs 256 interrupt gates. Keep the 16-byte stub stride and vector numbers in `kernel/x86.S` synchronized with `SIDT` and the ASL timer driver. Vector 3 handles the controlled `XBRK` call. Fatal stubs halt with their vector in EAX, and the spurious LAPIC vector returns without an EOI.
- The PIT, LAPIC timer, and PS/2 keyboard stubs latch their vector without entering AML. They use the same APIC priority class, so an in-service interrupt holds off the others until ASL issues EOI. Read PS/2 data in the IRQ dispatcher before acknowledging the interrupt. Enable maskable interrupts inside `XWAI` or while running a native task. During native execution, the stubs save the task frame and return to the scheduler stack. Issue EOI from ASL with interrupts disabled.
- The ASL scheduler alone owns the runnable queue. `SSPN` builds the initial frame for `acpi_run_task`, and the timer entry saves that same frame layout. Vector `0x22` exits a native task. Reclaim the task's stack only after switching back to the scheduler stack.
- SMP uses one shared ASL runnable queue and a native scheduler lock. All ASL scheduler entry points after SMP release must run under that lock. `SSTP` drops it only while a task runs or the CPU waits for an interrupt, then reacquires it before touching shared ASL state. Subsystem locks (`XSBL`/`XSBU`, IDs 0-15) nest inside it in increasing ID; never take the scheduler lock, idle, or enter ring 3 while holding one (`LOCKORDER` on serial reports violations). ASL that runs without the scheduler lock and touches non-integer objects must run inside `XUEN`/`XULV` (see `SMP_SCALING.md`). Subsystem lock 0 is the mm lock (`MMLK`): `SSTP` resolves lazy anonymous faults without the scheduler lock (`UFFT`), so any new code that adds, changes or removes user page-table entries or range records of an address space other threads may run in must hold it (`XSBN`/`XSBU`, or run inside one of the wrapped methods listed above `MMLK`). Code without the scheduler lock never calls `SQAP` or the wait-list wakers: it marks readiness changes with `XWKA`/`XWKB` (never write socket marks as ASL names) and queues woken tasks with `XWKQ`, which `SSTP` applies after its next `XSLK`. Per-CPU scheduler stacks, pending vectors, CR3 state, user stack, XSAVE pointer, and TSS are addressed through the kernel GS base; keep the offsets in `kernel/x86.S` synchronized with `struct acpi_cpu_local` in `kernel/boot.c`.
- Each CPU needs a private TSS descriptor and IDT. Ring-3 entry uses `swapgs` to switch from the zero user GS base to the CPU-local kernel base, and user return swaps back. Keep TSS RSP0 updated to the selected task's supervisor stack before `iretq`. Local timer interrupts preempt tasks on every CPU; only the BSP timer advances global time and wakes timeout waiters. Route legacy I/O APIC interrupts to the BSP.
- For ring-3 dispatch, keep the TSS RSP0 and `XRUN` syscall stack top on the selected task's supervisor stack. The syscall entry builds the same saved frame as the timer and returns to ASL on the scheduler stack. Dispatch with the selected task's private CR3 and restore the kernel CR3 before accessing the scheduler stack. Refresh the shared supervisor-only upper entries before dispatch. Validate syscall buffers against the calling task's ranges and translate through its private page tables while running in the kernel root.
- Keep the register frame in `kernel/x86.S`, the generated `aml_interrupt_BRKP` bridge, and the `REGS` labels and indexing in `kernel/kernel.asl` in agreement. The current frame is 20 little-endian 64-bit slots. `BRKP (Arg0)` receives a context-owned buffer copy, formats the register values, and writes them over COM1.
- Use the interrupt bridge to enter ASL while another AML method is running. The normal host method wrappers collect AML objects and release mutexes, so they are unsuitable for reentering the active context from the trampoline.
- The kernel heap (`kernel/early-memory.c`) starts in a 16 MiB static arena and grows in 8 MiB chunks taken from the top of physical memory (`acpi_heap_take`). The page allocator (`PALC`/`PDEL` → native `XPAL`/`XPFR`, under `frontier_lock`, safe without the scheduler lock) takes fresh pages from the bottom of the same frontier, so memory runs out only when they meet. Pages on its free list never return to the frontier. Free-memory figures use `PAVL`, which subtracts heap pages (`XHPG`).

## Build and Verify

Run these from the repository root:

```sh
make -C acpi-kernel
make -C acpi-kernel -j2 check check-uefi
```

- Use `make -C acpi-kernel run` for an interactive BIOS boot or `make -C acpi-kernel run-uefi` for OVMF. See `README.md` for toolchain requirements and path overrides.
- Inspect `target/acpi-kernel/serial.log` and `serial-uefi.log` for boot results. Both checks expect GDT and IDT load messages, the ASL breakpoint handler, all 20 register values, a message confirming execution resumed after `int3`, PIT delivery via the MADT IRQ 0 override, successful calibration, a periodic LAPIC tick count of 100, and the ring-3 `hello.elf` prompt, a greeting after injected PS/2 keystrokes, and exit status zero.
- When changing code generation or compiler flags, inspect `kernel.bc` for `noredzone` and disassemble `kernel.elf` to check that the final executable uses no SIMD registers. Run `cargo test --locked` and `cargo clippy --locked -- -D warnings` when changing AMLAOT.
- Build products and VM logs belong under `target/acpi-kernel/`.

## Userspace Recipes

- The acpi-kernel is Linux-compatible. Userspace applications do not need kernel-specific cross-compilation headers; treat the build environment as a standard Linux one.
- QEMU runs are KVM-only (`-enable-kvm`, `-cpu host`); TCG is not a supported target. Guest binaries may use host ISA features such as AVX — do not rebuild them for baseline x86-64.
- st (`recipes/st`) runs the shell on a unix socket pair marked with `TIOCMAKESTREAM` instead of a pty, and edits canonical input itself. The kernel owns job control: sessions and process groups (`PRPG`, `PRSI`), the slave's controlling session and foreground group (`STSI`, `STPG`), VINTR/VQUIT/VSUSP in master writes (`STIS`), SIGTTIN for background reads (`STBG`), and stop/continue (`PRJS`, parked tasks in `TSST`). st forwards those characters unedited and keeps `setsid` and `TIOCSCTTY`. `scripts/run-guest-test.sh tty-job-control` checks it, and `tty-cmatrix` checks that ^C ends an ncurses program under bash.
- busybox applets are installed as `/bin/<applet> -> /bin/busybox` symlinks by `scripts/pack-xorg-disk.sh` for every applet without a real binary; names owned by packaged tools are skipped.
- busybox (`recipes/busybox/recipe`): `networking/tc.c` references CBQ traffic-control structs (`tc_cbq_lssopt`, `tc_cbq_wrropt`, `tc_cbq_fopt`, `tc_cbq_ovl`) and constants (`TCA_CBQ_*`, `TCF_CBQ_*`) that were removed from Linux UAPI headers in kernel 6.x. The fix is to disable `CONFIG_TC` in the busybox `.config` before `make oldconfig` runs. The `tc` applet is not needed by this image.- apk (`recipes/apk-tools`, apk-tools 3.0.x): the desktop's `/bin/apk` is `config/apk-wrapper`, which runs `/usr/lib/apk-tools/apk` with `/` as root against Alpine's repositories in `config/apk` (mirrored to `/etc/apk`). Alpine packages may replace image files such as `/lib/ld-musl-x86_64.so.1`, libssl, or libz; the wrapper snapshots the base files on first use and adds their new owners to the world file so `apk del` never removes them. Keep the Alpine signing keys in `config/apk/keys` in sync with Alpine's `alpine-keys` package. `scripts/run-guest-test.sh net-apk` checks install, run, and removal against the live repositories.
