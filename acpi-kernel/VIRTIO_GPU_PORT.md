# VirtIO GPU (2D) for the ASL kernel

Goal: the desktop VM runs on `virtio-vga`. The kernel drives it as a
virtio-gpu 2D device. Xvfb renders straight into the scanout resource's
guest pages, and a present becomes a `TRANSFER_TO_HOST_2D` plus a
`RESOURCE_FLUSH` command, with no copy by the guest CPU. The pointer becomes
a hardware cursor plane. Minecraft, NetSurf, st and everything else on X
get this for free. Bochs `-vga std` stays as the fallback.

Each step should leave the kernel booting and `make -C acpi-kernel check
check-uefi` passing. A step is ticked only once a guest test or a
screendump proves that it works.

## What "2D acceleration" buys, and what it does not

virtio-gpu 2D does not draw anything for the guest. Mesa llvmpipe still
renders every Minecraft frame on the guest CPUs. What 2D removes is the
**present path**, which today costs this much per frame:

1. llvmpipe → X, through MIT-SHM `XShmPutImage` (Mesa `glx=xlib`). One copy
   into Xvfb's screen pixmap. It stays.
2. Xvfb `amlaot-guest.c`: damage refinement that compares against two
   `scanout_shadow` pages, then copies into the shadows. **Removed.**
3. Kernel `FBPR`/`FBRC`/`FBUC`: AML walks every row and page, translates
   user pages with `UPHY`, and queues spans. `XFBX` then copies them into
   write-combining VRAM with the scheduler lock dropped. **Removed.** The
   host does the copy with a native memcpy inside QEMU.
4. QEMU scans the VGA BAR for dirty pages to find what changed. **Removed.**
   `RESOURCE_FLUSH` names the rectangles.

From the saved desktop logs (`target/acpi-kernel-xorg-desktop/*.log`,
`AMLDRAG` lines), a full 1920x1080 present takes about 13 ms (25 MB in
40 ms, about 630 MB/s). Step 3 alone takes 2.5 to 3 ms per MB. A
Minecraft window redraws all of its pixels every frame, so at 1080p the
present path costs close to one frame budget at 60 fps before llvmpipe
draws anything. The gain depends on the window size and is measured in V0
and M1. The plan does not assume it.

Real 3D acceleration (virgl or venus) needs a DRM render-node uAPI and a
Mesa virgl or venus winsys. That is phase X, and it builds on the transport
and resource code written here.

## Starting point

### Reusable

- `kernel/virtio.asl`: PCI scan (`PCFD`), MSI-X programming (`PMSX`),
  contiguous page allocation (`PCON`), and legacy split rings (`VQST`,
  `VQUO`). `virtio-blk.asl` and `net-virtio.asl` show the submit, poll and
  complete pattern.
- fbdev (`VNTY == 12`): `FBIOGET_VSCREENINFO` and `FBIOGET_FSCREENINFO`
  (0x4600, 0x4602), the private present ioctls 0x46F0 to 0x46F3 (`FBPR`),
  the owner and `FBBZ` close race handling, the console (`FBAD`, `FBVA`
  and the boot.c shadow), and the PAT write-combining selection (`FBCA`).
- `userspace/xorg-guest.c` (the Xvfb glue): open, damage tracking, the
  present paths, and `AMLDRAG` timing reports.
- `scripts/boot-check.py`: QMP `screendump`, used to check pixels.
- The `MMIO` mapping helper and `MAP_SHARED` of memfd page lists.

### Missing

| Gap | Today |
|---|---|
| Virtio 1.0 **modern** PCI transport (vendor capabilities, common/notify/ISR/device config in a memory BAR, 64-bit queue addresses). virtio-gpu has no legacy interface | Only legacy I/O BAR (`disable-modern=on` for blk and net) |
| A virtio-gpu control queue and cursor queue driver | none |
| `mmap` of `/dev/fb0` | `ENODEV` (the `VNTY == 12` check in the mmap path) |
| Console drawing into a RAM-backed scanout with explicit flushes | The console writes VRAM directly |
| Xvfb backend that renders into the mapped scanout | Xvfb `malloc`s its screen and copies it |
| A hardware cursor in Xvfb | `mi` software sprite, which damages the scene |

## Design decisions

- **QEMU device:** `-vga none -device virtio-vga` (PCI `1af4:1050`, class
  VGA). Its VGA-compatible part gives firmware and Limine a linear GOP
  framebuffer, so the boot console works as it does today. Once the
  kernel issues `SET_SCANOUT`, QEMU switches the device to virtio mode for
  good, until the device is reset. A Makefile switch `XORG_GPU=virtio|std`
  selects it. The default stays `std` until M2.
- **Who owns the display:** the kernel. The ASL driver brings up the device
  when the first owner opens it (in `FBFP`, as Bochs flipping does now).
  It creates **one** 2D resource the size of the scanout
  (`B8G8R8X8_UNORM` = 2, which matches the existing
  red 16 / green 8 / blue 0 layout), attaches its backing, and sets scanout
  0. Userspace never sees virtio commands.
- **Backing memory:** physically contiguous pages from `PCON` when the size
  fits (one `mem_entry`). Otherwise a scatter list, built once. The pages
  are mapped into the kernel at `FBVA` (write-back, not write-combining:
  this is ordinary RAM now), and into the owner on `mmap` of `/dev/fb0`.
  They are never freed while the device runs.
- **Present:** a new private ioctl 0x46F4 (`GUEST_FB_FLUSH_RECTS`), which
  reuses the `FBRQ`/`FBRL` packed rectangle format and its limit of 64. For
  each rectangle it queues `TRANSFER_TO_HOST_2D`, then sends one
  `RESOURCE_FLUSH` over their bounding box, fenced. The ioctl returns
  after the fence has completed. A copy into the backing that
  races the host's read can only tear one frame, never fault, because the
  pages stay mapped. 0x46F0 to 0x46F3 keep working on virtio. They write
  into the backing, then flush, so old clients and tests run unchanged.
- **No double buffering in the first version:** 2D transfers copy into a
  host-side resource, so the guest backing is free again once the fence
  completes. If tearing shows up, a second resource with `SET_SCANOUT`
  flips is step G7.
- **Command memory:** a fixed set of pages from `PCON`, allocated at device
  init: a command ring of N slots with the request and response in the
  same page, plus the cursor image page. Nothing comes from the 512 KiB
  early arena per present, and no AML `Buffer` is created per present
  (see the no-free arena flatline of 2026-11-28).
- **Waiting:** first, poll the used ring with a **time-based** deadline
  (timer ticks or TSC), never an iteration count. See the VBRQ lesson in
  memory: inlined intrinsics made loop-count timeouts too short. Then an
  MSI-X vector with the caller sleeping, and the scheduler lock dropped as
  in the `FBBZ` pattern (G4).
- **Concurrency:** one control queue lock. Submission runs under it, and
  completion is matched to the request by the descriptor head. Only the
  owner presents; the console flushes from the BSP timer.
- **Features:** negotiate `VIRTIO_F_VERSION_1` (bit 32) and
  `VIRTIO_GPU_F_EDID` (bit 1, optional). Never negotiate `VIRGL` (bit 0)
  in this plan.
- **Resolution:** take the size from `GET_DISPLAY_INFO` scanout 0 if it is
  enabled. Otherwise keep the Limine/GOP size. Resizing at run time (the
  display config event, then RandR in Xvfb) is phase X.

## Virtio-gpu reference (spec 1.2, §5.7)

- Queues: 0 = controlq, 1 = cursorq. Device config: `events_read`,
  `events_clear`, `num_scanouts`, `num_capsets` (u32 each).
- Control header (24 bytes): `type`, `flags` (bit 0 `FENCE`), `fence_id`
  u64, `ctx_id`, `ring_idx` plus padding.
- Commands: `GET_DISPLAY_INFO` 0x100, `RESOURCE_CREATE_2D` 0x101,
  `RESOURCE_UNREF` 0x102, `SET_SCANOUT` 0x103, `RESOURCE_FLUSH` 0x104,
  `TRANSFER_TO_HOST_2D` 0x105, `RESOURCE_ATTACH_BACKING` 0x106,
  `RESOURCE_DETACH_BACKING` 0x107, `GET_EDID` 0x10A. Cursor:
  `UPDATE_CURSOR` 0x300, `MOVE_CURSOR` 0x301. Responses: `OK_NODATA`
  0x1100, `OK_DISPLAY_INFO` 0x1101, `OK_EDID` 0x1104, errors 0x1200 and
  above.
- `TRANSFER_TO_HOST_2D`: `rect`, `offset` (byte offset of the rect's
  top-left in the backing, `y * stride + x * 4`), `resource_id`.
- Modern PCI capabilities (vendor capability id 0x09, `cfg_type`):
  1 common, 2 notify (plus `notify_off_multiplier`), 3 ISR, 4 device,
  5 PCI config access. Common config offsets: feature select/value
  0x00/0x04, driver feature select/value 0x08/0x0C, `msix_config` 0x10,
  `num_queues` 0x12, `device_status` 0x14, `config_generation` 0x15,
  `queue_select` 0x16, `queue_size` 0x18, `queue_msix_vector` 0x1A,
  `queue_enable` 0x1C, `queue_notify_off` 0x1E, `queue_desc` 0x20,
  `queue_driver` 0x28, `queue_device` 0x30.

## Phase V: probe and measure (before writing the driver)

- [x] V0. Baseline. Run Minecraft (the same world, view distance and
      window size each time) and a full-screen `x11perf -putimage500`
      and `glxgears` on today's Bochs path. Record the FPS, the `AMLDRAG`
      present totals, and a `scripts/kprof` profile. Write down the
      share of time spent in `FBRC`/`FBUC`/`XFBX` and in Xvfb
      `refine_damage`/`remember_scanout`. This tells whether the plan pays
      off at Minecraft's real window size. Save the logs under
      `target/acpi-kernel-xorg-desktop/virtio-gpu-baseline/`.
- [x] V1. Boot the current desktop with `-vga none -device virtio-vga`
      with no driver changes. Check that OVMF gives Limine a linear GOP
      framebuffer (`QemuVideoDxe` drives virtio-vga's VGA side;
      `VirtioGpuDxe` would give a Blt-only GOP with no framebuffer
      address), that the console draws, and that Xvfb runs on the
      fallback write path. Record the PCI BAR layout (`lspci -vv` from the
      guest's pciutils) and the virtio vendor capabilities. If Limine gets
      no framebuffer, fall back to `-device virtio-gpu-pci` beside
      `-vga std`, and make the kernel switch QEMU's console (open
      question 1).

## Phase T: modern virtio transport

- [x] T1. `VMOD (cfg)` in `virtio.asl`: walk the capability list, map the
      BARs of the common, notify, ISR and device config regions with
      `MMIO` (uncached), and return a small descriptor (stored in a
      `PCON` page, not the arena). Keep it next to the legacy helpers;
      blk and net keep using legacy.
- [x] T2. Reset, `ACKNOWLEDGE|DRIVER`, 64-bit feature negotiation,
      `FEATURES_OK` check, `DRIVER_OK`. Set `FAILED` on any error and
      leave the device alone.
- [x] T3. `VQSM (dev, index)`: queue select, size (capped at 64), split ring
      areas from `PCON` with 64-bit addresses (no 2^44 limit),
      `queue_enable`, and the notify address from `queue_notify_off *
      notify_off_multiplier`. Reuse the legacy ring layout and the
      used-index polling code.
- [x] T4. Test `virtio-modern`: a guest test with
      `-device virtio-gpu-pci` that brings up both queues, then sends
      `GET_DISPLAY_INFO` and prints scanout 0's size on serial. Optional
      check that the transport is generic: move virtio-net to modern behind
      a flag. Not required.

## Phase D: virtio-gpu kernel driver (`kernel/virtio-gpu.asl`)

- [ ] D1. Command layer: a fixed pool of command and response slots, a
      descriptor chain of two descriptors per command (request read-only,
      response write), submit, and wait with a time-based deadline. The
      response type is checked, and errors go to serial with the command
      type. Command helpers live in `virtio-gpu.asl`; add an
      `include` next to `virtio-blk.asl`.
- [ ] D2. Bring-up: `GET_DISPLAY_INFO` (and `GET_EDID` if negotiated, for
      logging only), `RESOURCE_CREATE_2D` (id 1, format 2), backing from
      `PCON` or a scatter list, `RESOURCE_ATTACH_BACKING`, then
      `SET_SCANOUT` 0 → resource 1, then a full transfer and flush. On
      failure, return zero and keep the Bochs or GOP path. Test: a
      screendump shows a solid test pattern written by the kernel.
- [ ] D3. Console handoff: before `SET_SCANOUT`, copy the current console
      image into the backing. Point the console's drawing at the backing
      (`FBVA` remapped write-back; disable the boot.c shadow, which is no
      longer needed because reads from RAM are cheap). Mark dirty rows,
      and flush them from the BSP timer at no more than 60 Hz while no
      client owns the screen. Test: `make check-uefi` with
      `XORG_GPU=virtio` shows the boot messages and the prompt in a
      screendump after the handoff.
- [ ] D4. fbdev on virtio: `FBIOGET_*` report the resource's size and its
      dense stride (`line_length = width * 4`), and `smem_len` the backing
      size. `write`/`pwrite` copy into the backing and mark rows dirty.
      0x46F0 to 0x46F3 copy into the backing, then flush the rectangles
      (no page flip; 0x46F3 is the same as 0x46F2). Existing Xvfb runs
      unchanged. Test: the current desktop on virtio-vga, with a
      screendump.
- [ ] D5. `mmap` of `/dev/fb0`: `MAP_SHARED`, offset 0, length ≤
      `smem_len`, `PROT_READ|PROT_WRITE`, write-back. Map the backing pages
      into the caller as non-owned leaves (`munmap` and exit must not free
      them; follow how memfd pages are kept). Bochs keeps `ENODEV` so the
      fallback is visible. Test `fb-mmap`: map, write a pattern, flush,
      screendump.
- [ ] D6. Ioctl 0x46F4 `GUEST_FB_FLUSH_RECTS` `{count, boxes[]}` (the
      0x46F2 layout without the pixel pointer): transfer each box, flush
      the bounding box, and wait for the fence. Only the owner may call
      it (`FBOW`, `EBUSY` otherwise). It returns `ENOTTY` on Bochs, so
      clients can detect virtio.
- [ ] D7. Owner close and exit: when the owner closes, the console takes the
      screen back with a full flush. Because the console and the client
      share one resource, the console redraws its text over it. Keep the
      `FBBZ` close race handling.

## Phase X11: Xvfb backend (`userspace/xorg-guest.c`)

- [ ] X1. At `amlaot_xorg_geometry`, try `mmap` on `/dev/fb0`. If it
      works, use the mapping as the Xvfb screen pixmap's storage instead of
      `published` (vfb's `pfbMemory`). Skip the scanout shadows and
      `refine_damage`. Open `O_RDWR`.
- [ ] X2. Present on virtio: in the block handler, take the screen damage
      region (as today), clip it to at most 64 boxes (merge into the
      extents when there are more), call 0x46F4, then empty the damage.
      Extend `AMLDRAG` with a `virtio=1` path and the time from submit to
      fence.
- [ ] X3. Hardware cursor: implement `miPointerSpriteFuncRec` (realize,
      set, move) on top of two new ioctls. 0x46F5 sets the cursor image: a
      64x64 ARGB image plus hotspot, which the kernel uploads with
      `RESOURCE_CREATE_2D` (id 2, `B8G8R8A8_UNORM` = 1), a transfer, and
      `UPDATE_CURSOR` on the cursor queue. 0x46F6 moves it with
      `MOVE_CURSOR`, without a fence. When neither ioctl works, keep `mi`
      software sprites. Test: drag a window with a big cursor, and compare
      `AMLDRAG` damage pixels before and after.
- [ ] X4. Pacing: when the previous flush's fence has not completed yet,
      fold the new damage into the next frame instead of blocking the
      server (non-blocking variant of 0x46F4 with a flag, and poll for the
      fence in the block handler). Only if V0 or M1 shows the X server
      stalling on the fence.

## Phase M: Minecraft and the desktop

- [ ] M1. Repeat V0 on virtio-vga. Compare the FPS, the present totals, and
      the kprof share of `FBRC`/`FBUC`/`XFBX`, which should drop to near
      zero. Write the numbers in "Results" below.
- [ ] M2. Make `XORG_GPU=virtio` the default for `run-xorg-uefi` and the
      desktop guest tests, keep `std` covered by `make check-uefi`, and
      document the switch in `README.md`.
- [ ] M3. Smoke test under virtio: st, dwm, picom, NetSurf, `nsxiv`,
      `doomgeneric`, `glxgears`, and Minecraft online for 10 minutes (an
      open bug: the VM died ~410 s into online play. Check for it here,
      and tell it apart from a GPU fence timeout by the serial log).

## Phase G: speed after the switch

- [ ] G1. If V0 shows MIT-SHM `XShmPutImage` → `fbCopyArea` (copy 1) is now
      the biggest present cost, look at Mesa's xlib swrast present path
      (`xlib_sw_winsys` `XShmPutImage`). The server-side copy is required
      by X semantics, but check it runs with `rep movsb` or AVX `memcpy`
      (guest musl or llvm intrinsics), not a byte loop.
- [ ] G2. Coalesce transfers: send one `TRANSFER_TO_HOST_2D` per dense
      row band instead of one per box when the boxes are small and
      many (AMLDRAG shows 400+ rects per second while dragging).
- [ ] G3. Enlarge the controlq to batch a frame's transfers and its flush
      under a single notify (one VM exit per frame).
- [ ] G4. MSI-X completion for the controlq: the waiter sleeps instead of
      polling, with the scheduler lock dropped. Measure the CPU time
      that polling costs first.
- [ ] G5. picom on virtio: check that its present path (XRender to the
      root window) damages only what changed.
- [ ] G6. QEMU host side: compare `-display gtk` with `-display sdl` for
      the time QEMU's main thread takes per flush, on the host (`perf top
      -p <qemu>`).
- [ ] G7. Double-buffered scanout (two resources, flips with
      `SET_SCANOUT`), only if tearing is visible during transfers.

## Phase X: later

- Resizing at run time: `VIRTIO_GPU_EVENT_DISPLAY` → `GET_DISPLAY_INFO` →
  new resource → RandR in Xvfb, so the QEMU window size becomes the guest
  resolution.
- A minimal DRM/KMS uAPI (`/dev/dri/card0`, dumb buffers, atomic) for the
  stock Xorg `modesetting` driver or Wayland compositors. Needed for
  little that runs today.
- 3D: virgl (`VIRTIO_GPU_F_VIRGL`, `-device virtio-vga-gl`, Mesa
  `virgl` gallium driver on a DRM render node) or venus (Vulkan, with
  blob resources and host-visible memory). This is what actually speeds
  up Minecraft's rendering on the host GPU. It needs the DRM ioctls
  `VIRTGPU_*` emulated in the kernel, plus GBM/DRI3 in X or EGL. Large.

## Risks and open questions

1. **Boot framebuffer on virtio-vga.** If OVMF binds `VirtioGpuDxe`
   instead of `QemuVideoDxe`, Limine gets no linear framebuffer. V1
   answers this. The fallback is two devices, with the QEMU console
   switched from the monitor (`console` command), or a kernel-only boot
   console.
2. **Host page access while the guest writes.** The host reads the backing
   during `TRANSFER_TO_HOST_2D`. If Xvfb draws into the same pages at the
   same moment, at most one frame tears. This is accepted (see
   double buffering in G7).
3. **SMP races:** the console timer flush and owner presents both use the
   control queue. Everything goes through one lock, and the console does
   not flush while an owner exists.
4. **Memory:** 1080p backing = 8.3 MB (2025 pages). Contiguous `PCON` may
   fail late in uptime. Bring the device up at first fbdev open (early in
   the desktop boot) and keep it for the lifetime of the boot.
5. **Gains at small windows:** if Minecraft runs in an 854x480 window, the
   present path is only about 1.6 MB per frame, and llvmpipe dominates.
   V0 decides whether that is the case. Run Minecraft full-screen for
   the comparison either way.

## Results

### V0 (2026-11-28, Bochs `-vga std`, partial)

Minecraft 1.21.11, render distance 2, full screen 1920x1080: **24 FPS**
(reported by the user). Log:
`target/acpi-kernel-xorg-desktop/virtio-gpu-baseline/minecraft-rd2-24fps.serial.log`.

Steady in-game seconds (t=25-31 s in that log), per second of wall time:

| damage | bytes written | present | prepare | submit | finish |
|---|---|---|---|---|---|
| ~50 Mpix (= 24 x 1080p) | ~200 MB | 96-140 ms | 1-40 ms | 65-89 ms | 4-15 ms |

So a full 1080p Minecraft frame costs about **5 ms** in Xvfb's present
path out of a 41.7 ms frame (about 12%). Seconds where `prepare`
(`refine_damage`) dominates (t=31-33 s: 77-98 ms prepare, almost no
bytes) are frames that barely changed but were still compared in full.

What this means for the plan: if the present is on Minecraft's critical
path (Mesa xlib waits for the server after `XShmPutImage`), removing it
gives at most about 41.7 → 36 ms, **about 27-28 FPS**. llvmpipe and the
JVM own the other ~88% of the frame. Virtio-gpu 2D is still worth doing
for the desktop (and frees an Xvfb thread), but it will not double
Minecraft's FPS; only 3D (Phase X) or faster llvmpipe would.

Still missing for V0: a `scripts/kprof` profile during Minecraft (needs
an interactive run: `make run-xorg-uefi-profile`), `x11perf -putimage500`,
and `glxgears`.

### V1 (2026-11-28, `-vga none -device virtio-vga`, unchanged kernel)

Probe logs: `target/acpi-kernel-xorg-desktop/virtio-gpu-v1/`
(`serial.log`, `info-pci.txt`, `shot.png`), booted with `snapshot=on`.

- **Risk 1 is closed:** OVMF hands Limine a linear 1920x1080 GOP
  framebuffer at BAR0. The console draws, X starts, and dwm, conky and
  the wallpaper render correctly (`shot.png`).
- PCI `00:02.0` `1af4:1050` (modern-only virtio-gpu, no I/O BAR):
  - BAR0: 8 MiB prefetchable VGA VRAM at `0xc0000000`. 1080p (7.9 MiB)
    fits once, so there is no room for a second page.
  - BAR2: 16 KiB 64-bit prefetchable at `0x380000000000`, which holds the
    virtio capabilities. T1 must map a BAR above 4 GiB.
  - BAR4: 4 KiB MMIO at `0xc0812000` (stdvga MMIO registers).
- `FBFP` rejects the device (it looks for `1234:1111`), so Xvfb falls
  back to the row-write path: about 270 MB/s (215 KB in about 0.8 ms),
  less than half the Bochs flip path. **Until D4/X2 land, virtio-vga is
  slower than std**; keep `std` as the default until M2.
- OVMF's debug console (`-debugcon`) prints nothing (release build), so
  which DXE driver bound the device was not visible; the result is what
  matters.

### T (2026-11-28, transport done)

- `kernel/virtio.asl` now has the modern transport. `VMOD` walks the
  capabilities and maps each type at `GPVA + (type - 1) * 4` pages
  (`0xFFFFFF0000210000`, 16 pages). It keeps the first capability of each
  type and enables memory decoding and bus mastering with INTx off. `VMIN`
  resets the device (with a 100 ms TSC deadline), negotiates 64-bit
  features, and checks `FEATURES_OK`. `VQSM` sets up split queues of at most
  64 entries in the legacy layout. `VMOK` sets `DRIVER_OK`. `VQRQ` is a
  synchronous request with two descriptors and a TSC deadline; it is only
  for bring-up, and D1 replaces it with a slot pool.
- `kernel/virtio-gpu.asl` `GPIN` runs at boot after `NVIN`. It brings up
  controlq and cursorq and sends `GET_DISPLAY_INFO`. It does not
  `SET_SCANOUT`, so the GOP framebuffer and the Bochs-style path stay in use.
- Results, logs in `target/acpi-kernel-xorg-desktop/virtio-gpu-t4/`:
  - `-vga none -device virtio-vga`: features `VERSION_1` (EDID offered,
    not taken), controlq 64 (the device offers 256), cursorq 16, one
    scanout, 1280x800 enabled. The desktop renders (`vga/shot.png`).
  - `-vga std -device virtio-gpu-pci`: same result, and the desktop still
    renders on std.
  - `-vga std` alone: no device, so `GPIN` returns silently.
    `make check check-uefi` passes.
- **Resolution, for D2:** QEMU's virtio-gpu reports `xres`/`yres`, which
  default to 1280x800, not the 1920x1080 GOP mode. With
  `-device virtio-vga,xres=1920,yres=1080` it reports 1920x1080. So
  `XORG_GPU=virtio` passes `xres`/`yres`, and D2 keeps the GOP size when
  the device's size differs. That avoids an X geometry change mid-boot.
- Bugs found along the way: `VMBR` changes `PCIX`, so read the
  capability's offset and length before calling it. The descriptor slots
  must match the capability type order.

