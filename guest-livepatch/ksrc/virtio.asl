    // PCI and transitional (legacy I/O BAR) virtio helpers shared by the
    // virtio-blk and virtio-net drivers.
    External (XPIO, MethodObj)

    // Config address of the first bus-0 device whose ID dword is Arg0, or zero.
    Method (PCFD, 1, NotSerialized)
    {
        Local0 = 0x80000000
        While (Local0 < 0x80010000)
        {
            PCIX = Local0
            If (PCDT == Arg0) { Return (Local0) }
            Local0 += 0x800
        }
        Return (Zero)
    }

    // Enable I/O and memory decoding and bus mastering with INTx disabled
    // (memory decoding is for an MSI-X table BAR). Returns the
    // legacy virtio I/O BAR0 base, or zero if BAR0 is not an I/O BAR.
    Method (VIOB, 1, NotSerialized)
    {
        PCIX = Arg0 + 0x10
        Local0 = PCDT
        If (!(Local0 & One) || Local0 >= 0x10000) { Return (Zero) }
        PCIX = Arg0 + 4
        PCDT = (PCDT & 0xFFFF) | 0x407
        Return (Local0 & 0xFFFC)
    }

    // Reserve Arg0 physically consecutive, zeroed pages below 2^44 (legacy
    // virtio queue PFNs are 32 bits). Returns the physical address or zero.
    Method (PCON, 1, NotSerialized)
    {
        Local0 = Arg0 * PGSZ
        Local3 = Zero
        Local4 = One
        While (PEND - PNXT < Local0)
        {
            Local2 = PALC ()
            If (!Local2)
            {
                Local4 = Zero
                Break
            }
            // Hold any tail pages until the next usable range has been found.
            XSTQ (HHDO + Local2, Local3)
            Local3 = Local2
        }
        Local1 = Zero
        If (Local4 && !(PNXT >> 44))
        {
            Local1 = PNXT
            PNXT += Local0
            PUSE += Arg0
        }
        While (Local3)
        {
            Local2 = XVWD (HHDO + Local3, Ones)
            PDEL (Local3)
            Local3 = Local2
        }
        If (Local1)
        {
            Local2 = Zero
            While (Local2 < Local0)
            {
                XCLR (HHDO + Local1 + Local2)
                Local2 += PGSZ
            }
        }
        Return (Local1)
    }

    // Queue size of the last VQST call.
    Name (VQSZ, Zero)

    // Select legacy queue Arg1 on I/O base Arg0, allocate a ring for its
    // device-chosen size and register it. Returns the ring's virtual address
    // (descriptors; available ring at size * 16; used ring at VQUO) or zero.
    Method (VQST, 2, NotSerialized)
    {
        XPIO (Arg0 + 14, 2, Arg1)
        VQSZ = XPIO (Arg0 + 12, 2, Ones)
        If (!VQSZ || VQSZ > 1024 || (VQSZ & (VQSZ - One))) { Return (Zero) }
        Local0 = (VQUO (VQSZ) + 6 + 8 * VQSZ + PGSZ - One) / PGSZ
        Local1 = PCON (Local0)
        If (!Local1) { Return (Zero) }
        XPIO (Arg0 + 8, 4, Local1 >> 12)
        Return (Local1 + HHDO)
    }

    // Offset of the used ring in a legacy ring of Arg0 entries.
    Method (VQUO, 1, NotSerialized)
    {
        Return ((Arg0 * 18 + 6 + PGSZ - One) & ~(PGSZ - One))
    }

    // Program MSI-X table entry zero of the device at config address Arg0 to
    // deliver vector Arg1 to the BSP, map the table at Arg2 and enable MSI-X
    // with every other entry masked. Returns the entry's virtual address or
    // zero. Must run on the BSP.
    Method (PMSX, 3, NotSerialized)
    {
        PCIX = Arg0 + 4
        If (!(PCDT & 0x100000)) { Return (Zero) } // no capability list
        PCIX = Arg0 + 0x34
        Local0 = PCDT & 0xFC
        Local1 = 48
        While (Local0 && Local1)
        {
            PCIX = Arg0 + Local0
            Local2 = PCDT
            If ((Local2 & 0xFF) == 0x11) { Break }
            Local0 = (Local2 >> 8) & 0xFC
            Decrement (Local1)
        }
        If (!Local0 || !Local1) { Return (Zero) }
        PCIX = Arg0 + Local0 + 4
        Local3 = PCDT
        PCIX = Arg0 + 0x10 + (Local3 & 7) * 4
        Local4 = PCDT
        If (Local4 & One) { Return (Zero) }
        If ((Local4 & 6) == 4)
        {
            PCIX = Arg0 + 0x14 + (Local3 & 7) * 4
            Local4 |= PCDT << 32
        }
        Local4 = (Local4 & ~0xF) + (Local3 & ~7)
        If (!(Local4 & ~0xFFF) || !MMIO (Arg2, Local4 & ~0xFFF)) { Return (Zero) }
        Local5 = Arg2 + (Local4 & 0xFFF)
        // Mask the function while the table is written.
        PCIX = Arg0 + Local0
        PCDT = (Local2 & 0xFFFF) | 0xC0000000
        Local6 = LREG (0x20, Ones)
        If (!X2EN) { Local6 >>= 24 }
        Local7 = ((Local2 >> 16) & 0x7FF) + One
        // Only the mapped page of the table is touched.
        If (Local7 > (PGSZ - (Local4 & 0xFFF)) / 16)
        {
            Local7 = (PGSZ - (Local4 & 0xFFF)) / 16
        }
        While (Local7)
        {
            Decrement (Local7)
            XDWD (Local5 + Local7 * 16 + 12, One)
        }
        XDWD (Local5, 0xFEE00000 | ((Local6 & 0xFF) << 12))
        XDWD (Local5 + 4, Zero)
        XDWD (Local5 + 8, Arg1)
        XDWD (Local5 + 12, Zero)
        PCIX = Arg0 + Local0
        PCDT = (Local2 & 0xFFFF) | 0x80000000
        Return (Local5)
    }

    // Virtio 1.0 modern PCI transport (spec 4.1.4). Only virtio-gpu uses it;
    // blk and net stay on the legacy I/O BAR. A device is one page whose
    External (XLDW, MethodObj)
    External (XSTW, MethodObj)
    External (XLDD, MethodObj)
    External (XSTD, MethodObj)
    // capability type t is mapped at slot (t - 1) * 8.
    Name (VMCC, Zero)  // common configuration, virtual address
    Name (VMNB, 8)     // notify region base
    Name (VMIS, 16)    // ISR status byte
    Name (VMDC, 24)    // device-specific configuration
    Name (VMNM, 32)    // notify_off_multiplier
    Name (VMPC, 40)    // PCI configuration address
    Name (VMFE, 48)    // negotiated features (64 bits)
    // Queue i's state starts at VMQB + i * VMQL: ring virtual address, size,
    // notify address, next available index, last used index harvested.
    Name (VMQB, 64)
    Name (VMQL, 40)
    Name (VMQN, 8)     // queues a device page can hold here
    Name (VMQR, Zero)
    Name (VMQS, 8)
    Name (VMQT, 16)
    Name (VMQA, 24)
    Name (VMQU, 32)

    // Microseconds to TSC cycles, for time-based device waits (never
    // iteration counts: inlined intrinsics shrink those).
    Method (VMUS, 1, NotSerialized)
    {
        Local0 = CTMH
        If (!Local0) { Local0 = 4000 } // uncalibrated: assume a fast TSC
        Return (XTSC () + Arg0 * Local0)
    }

    // Map Arg2 bytes at physical Arg1 uncached at virtual Arg0 (page
    // aligned, at most 4 pages). Returns the virtual address of Arg1.
    Method (VMMP, 3, NotSerialized)
    {
        Local0 = Arg1 & ~(PGSZ - One)
        Local1 = (Arg1 + Arg2 + PGSZ - One) & ~(PGSZ - One)
        If (Local1 - Local0 > 4 * PGSZ) { Local1 = Local0 + 4 * PGSZ }
        Local2 = Zero
        While (Local0 + Local2 < Local1)
        {
            If (!MMIO (Arg0 + Local2, Local0 + Local2)) { Return (Zero) }
            Local2 += PGSZ
        }
        Return (Arg0 + (Arg1 & (PGSZ - One)))
    }

    // Physical base of memory BAR Arg1 of the device at config address
    // Arg0, or zero for an I/O or unassigned BAR.
    Method (VMBR, 2, NotSerialized)
    {
        If (Arg1 > 5) { Return (Zero) }
        PCIX = Arg0 + 0x10 + Arg1 * 4
        Local0 = PCDT
        If (Local0 & One) { Return (Zero) }
        Local1 = Local0 & ~0xF
        If ((Local0 & 6) == 4)
        {
            PCIX = Arg0 + 0x14 + Arg1 * 4
            Local1 |= PCDT << 32
        }
        Return (Local1)
    }

    // T1: find the common, notify, ISR and device configuration capabilities
    // of the device at config address Arg0, map them in 16 pages from
    // virtual Arg1, and enable memory decoding and bus mastering (INTx
    // stays off: queues are polled). Returns the device page's virtual
    // address, or zero.
    Method (VMOD, 2, NotSerialized)
    {
        PCIX = Arg0 + 4
        If (!(PCDT & 0x100000)) { Return (Zero) } // no capability list
        Local7 = PALC ()
        If (!Local7) { Return (Zero) }
        Local7 += HHDO
        XCLR (Local7)
        XSTQ (Local7 + VMPC, Arg0)
        PCIX = Arg0 + 0x34
        Local0 = PCDT & 0xFC
        Local1 = 48
        Local6 = Zero // types found, one bit each
        While (Local0 && Local1)
        {
            PCIX = Arg0 + Local0
            Local2 = PCDT
            Local3 = (Local2 >> 24) & 0xFF // cfg_type
            If ((Local2 & 0xFF) == 0x09 && Local3 >= One && Local3 <= 4 &&
                !(Local6 & (One << Local3)))
            {
                PCIX = Arg0 + Local0 + 4
                Local4 = PCDT & 0xFF // bar
                PCIX = Arg0 + Local0 + 8
                Local5 = PCDT // offset, then the length above it
                PCIX = Arg0 + Local0 + 12
                Local5 |= PCDT << 32
                Local4 = VMBR (Arg0, Local4) // moves PCIX
                If (Local4)
                {
                    Local4 = VMMP (Arg1 + (Local3 - One) * 4 * PGSZ,
                        Local4 + (Local5 & 0xFFFFFFFF), Local5 >> 32)
                    If (Local4)
                    {
                        XSTQ (Local7 + (Local3 - One) * 8, Local4)
                        If (Local3 == 2)
                        {
                            PCIX = Arg0 + Local0 + 16
                            XSTQ (Local7 + VMNM, PCDT)
                        }
                        Local6 |= One << Local3
                    }
                }
            }
            Local0 = (Local2 >> 8) & 0xFC
            Decrement (Local1)
        }
        If ((Local6 & 0x1E) != 0x1E)
        {
            PDEL (Local7 - HHDO)
            Return (Zero)
        }
        PCIX = Arg0 + 4
        PCDT = (PCDT & 0xFFFF) | 0x406
        Return (Local7)
    }

    Method (VMST, 2, NotSerialized) // device_status: Ones reads
    {
        Local0 = XLDQ (Arg0 + VMCC)
        If (Arg1 == Ones) { Return (XBYT (Local0 + 0x14)) }
        XSTB (Local0 + 0x14, Arg1)
        Return (Zero)
    }

    // T2: reset the device on page Arg0, then ACKNOWLEDGE, DRIVER and accept
    // the offered subset of features Arg1 (VERSION_1 is always required).
    // Returns the negotiated features, or zero with the device FAILED.
    Method (VMIN, 2, NotSerialized)
    {
        Local0 = XLDQ (Arg0 + VMCC)
        VMST (Arg0, Zero)
        Local1 = VMUS (100000)
        While (VMST (Arg0, Ones))
        {
            If (XTSC () > Local1) { Return (VMFL (Arg0)) }
        }
        VMST (Arg0, One)
        VMST (Arg0, 3)
        XSTD (Local0, Zero)
        Local2 = XLDD (Local0 + 4)
        XSTD (Local0, One)
        Local2 |= XLDD (Local0 + 4) << 32
        Local2 &= Arg1 | 0x100000000
        If (!(Local2 & 0x100000000)) { Return (VMFL (Arg0)) }
        XSTD (Local0 + 8, Zero)
        XSTD (Local0 + 0x0C, Local2 & 0xFFFFFFFF)
        XSTD (Local0 + 8, One)
        XSTD (Local0 + 0x0C, Local2 >> 32)
        VMST (Arg0, 0x0B) // FEATURES_OK
        If (!(VMST (Arg0, Ones) & 8)) { Return (VMFL (Arg0)) }
        XSTW (Local0 + 0x10, 0xFFFF) // no configuration-change vector
        XSTQ (Arg0 + VMFE, Local2)
        Return (Local2)
    }

    Method (VMFL, 1, NotSerialized)
    {
        VMST (Arg0, VMST (Arg0, Ones) | 0x80) // FAILED
        Return (Zero)
    }

    // DRIVER_OK once the queues are set up.
    Method (VMOK, 1, NotSerialized)
    {
        VMST (Arg0, VMST (Arg0, Ones) | 4)
        Return (!(VMST (Arg0, Ones) & 0x40)) // not DEVICE_NEEDS_RESET
    }

    // T3: set up split queue Arg1 of the device on page Arg0 with at most
    // 64 entries, in the legacy ring layout (VQUO). Returns the ring's
    // virtual address, or zero.
    Method (VQSM, 2, NotSerialized)
    {
        If (Arg1 >= VMQN) { Return (Zero) }
        Local0 = XLDQ (Arg0 + VMCC)
        XSTW (Local0 + 0x16, Arg1)
        Local1 = XLDW (Local0 + 0x18)
        If (!Local1 || (Local1 & (Local1 - One))) { Return (Zero) }
        If (Local1 > 64) { Local1 = 64 }
        XSTW (Local0 + 0x18, Local1)
        Local2 = (VQUO (Local1) + 6 + 8 * Local1 + PGSZ - One) / PGSZ
        Local3 = PCON (Local2)
        If (!Local3) { Return (Zero) }
        Local4 = Local3 + Local1 * 16 // available ring
        Local5 = Local3 + VQUO (Local1) // used ring
        XSTD (Local0 + 0x20, Local3 & 0xFFFFFFFF)
        XSTD (Local0 + 0x24, Local3 >> 32)
        XSTD (Local0 + 0x28, Local4 & 0xFFFFFFFF)
        XSTD (Local0 + 0x2C, Local4 >> 32)
        XSTD (Local0 + 0x30, Local5 & 0xFFFFFFFF)
        XSTD (Local0 + 0x34, Local5 >> 32)
        XSTW (Local0 + 0x1A, 0xFFFF) // polled: no MSI-X vector
        Local6 = XLDQ (Arg0 + VMNB) + XLDW (Local0 + 0x1E) * XLDQ (Arg0 + VMNM)
        XSTW (Local0 + 0x1C, One)
        If (XLDW (Local0 + 0x1C) != One) { Return (Zero) }
        Local7 = Arg0 + VMQB + Arg1 * VMQL
        XSTQ (Local7 + VMQR, Local3 + HHDO)
        XSTQ (Local7 + VMQS, Local1)
        XSTQ (Local7 + VMQT, Local6)
        XSTQ (Local7 + VMQA, Zero)
        XSTQ (Local7 + VMQU, Zero)
        Return (Local3 + HHDO)
    }

    // Send a device-readable buffer (physical Arg2, Arg3 bytes) followed by
    // a device-writable one (Arg4, Arg5 bytes) on queue Arg1 of device
    // Arg0 and wait up to Arg6 microseconds. Synchronous: descriptors 0 and
    // 1 only, one request in flight. Returns the bytes the device wrote, or
    // Ones on timeout.
    Method (VQRQ, 7, NotSerialized)
    {
        Local0 = Arg0 + VMQB + Arg1 * VMQL
        Local1 = XLDQ (Local0 + VMQR)
        Local2 = XLDQ (Local0 + VMQS)
        If (!Local1) { Return (Ones) }
        XSTQ (Local1, Arg2)
        XSTQ (Local1 + 8, Arg3 | (One << 32) | (One << 48)) // NEXT -> 1
        XSTQ (Local1 + 16, Arg4)
        XSTQ (Local1 + 24, Arg5 | (2 << 32))                 // WRITE
        Local3 = Local1 + Local2 * 16 // available ring
        Local4 = XLDQ (Local0 + VMQA)
        XSTW (Local3 + 4 + (Local4 % Local2) * 2, Zero)
        Local4 = (Local4 + One) & 0xFFFF
        XSTW (Local3 + 2, Local4)
        XSTQ (Local0 + VMQA, Local4)
        XSTW (XLDQ (Local0 + VMQT), Arg1)
        Local5 = Local1 + VQUO (Local2) // used ring
        Local6 = (XLDQ (Local0 + VMQU) + One) & 0xFFFF
        Local7 = VMUS (Arg6)
        While (XLDW (Local5 + 2) != Local6)
        {
            If (XTSC () > Local7) { Return (Ones) }
        }
        XSTQ (Local0 + VMQU, Local6)
        Return (XLDD (Local5 + 4 + ((Local6 - One) % Local2) * 8 + 4))
    }
