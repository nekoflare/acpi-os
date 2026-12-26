    // Transitional PCI virtio-blk. The request machinery lives in boot.c
    // (acpi_blk_*): several requests in flight, writes queued in order,
    // and completions that do not hold the scheduler lock.
    Name (VBAR, Zero)
    Name (VQUE, Zero)
    Name (VDMA, Zero)
    Name (VCAP, Zero)
    Name (VFEA, Zero)
    Name (DBVC, 0x28) // MSI-X vector for request completions
    Name (DMXA, 0xFFFFFF0000201000) // MSI-X table mapping

    Method (VBIO, 3, NotSerialized)
    {
        Return (XPIO (VBAR + Arg0, Arg1, Arg2))
    }

    Method (VBIN, 0, NotSerialized)
    {
        Local0 = PCFD (0x10011AF4)
        If (!Local0) { Return (Zero) }
        VBAR = VIOB (Local0)
        If (!VBAR) { Return (Zero) }
        VBIO (18, One, Zero)
        VBIO (18, One, 3)
        VFEA = VBIO (Zero, 4, Ones)
        VBIO (4, 4, VFEA & 0x200) // FLUSH
        // Completions raise MSI-X entry 0. With MSI-X on, the legacy header
        // grows by the two vector registers, moving the capacity to 24.
        Local3 = PMSX (Local0, DBVC, DMXA)
        Local4 = 20
        If (Local3)
        {
            Local4 = 24
            VBIO (20, 2, 0xFFFF) // no configuration-change vector
        }
        VBIO (14, 2, Zero)
        Local1 = VBIO (12, 2, Ones)
        // Each request takes three descriptors; boot.c wants two at once.
        If (Local1 < 6 || Local1 > 128) { Return (Zero) }

        // Descriptor and available rings share the first page, used ring the
        // second. Request headers sit past the available ring (BLK_HEADERS).
        Local2 = PCON (2)
        If (!Local2) { Return (Zero) }
        VQUE = Local2 + HHDO
        XCLR (VQUE)
        XCLR (VQUE + PGSZ)
        Local2 = PALC ()
        If (!Local2) { Return (Zero) }
        VDMA = Local2 + HHDO
        XCLR (VDMA)
        VBIO (8, 4, (VQUE - HHDO) >> 12)
        If (Local3)
        {
            VBIO (22, 2, Zero)
            If (VBIO (22, 2, Ones)) { Local3 = Zero } // vector rejected: poll
        }
        VBIO (18, One, 7)
        VCAP = VBIO (Local4, 4, Ones) | (VBIO (Local4 + 4, 4, Ones) << 32)
        Local5 = Local1
        If (Local3) { Local5 |= 0x10000 }
        If (VFEA & 0x200) { Local5 |= 0x20000 }
        If (!XBIN (VQUE, Local5, VBAR, VCAP))
        {
            VCAP = Zero
            Return (Zero)
        }
        // Buffers for requests in flight: 64 for reads, the rest for queued
        // writes (8 MiB in all).
        Local6 = Zero
        While (Local6 < 2048)
        {
            Local2 = PALC ()
            If (!Local2) { Break }
            XBPG (Local2)
            Increment (Local6)
        }
        If (Local6 < 65)
        {
            VCAP = Zero
            Return (Zero)
        }
        Return (VCAP)
    }

    // Read one sector (Arg2 below PGSZ) or page at sector Arg1 into VDMA
    // and wait for it. Only the partition and superblock probes use this;
    // ext4 goes through EXRD, EXBW and EXSY.
    Method (VBRQ, 3, NotSerialized)
    {
        If (Arg0 || !VCAP) { Return (Zero) }
        Local0 = Zero
        If (Arg2 < PGSZ) { Local0 = 4 }
        Return (XBRD (Arg1, VDMA, Local0) == One)
    }

    // Disk waits. DKAS allows EXRD to defer a read for the running syscall;
    // EXRD then sets DKPD and fails, and SYSC parks the task on DKWH to
    // restart the syscall once the read has completed. A nonzero TSDW
    // instead waits for that write barrier and then returns from the call.
    Name (DKAS, Zero)
    Name (DKPD, Zero)
    Name (DKWH, Zero)

    Method (DKBK, 1, NotSerialized)
    {
        XSTQ (Arg0, DKWH)
        DKWH = Arg0
    }

    // Requeue waiters after a completion. Restarting ones simply retry.
    Method (DKWK, 0, NotSerialized)
    {
        Local0 = Zero
        Local1 = DKWH
        While (Local1)
        {
            Local2 = XVWD (Local1, Ones)
            Local3 = XVWD (Local1 + TSDW, Ones)
            Local4 = One
            If (Local3) { Local4 = XBFC (Local3) }
            If (Local4)
            {
                If (Local0) { XSTQ (Local0, Local2) }
                Else { DKWH = Local2 }
                If (Local3)
                {
                    // Undo the restart and return the barrier's result.
                    Local5 = XVWD (Local1 + TSFR, Ones)
                    XSTQ (Local5 + 15 * 8, XVWD (Local5 + 15 * 8, Ones) + 2)
                    Local6 = Zero
                    If (Local4 == 2) { Local6 = Zero - 5 } // EIO
                    XSTQ (Local5 + 14 * 8, Local6)
                    XSTQ (Local1 + TSDW, Zero)
                }
                SQAP (Local1)
            }
            Else { Local0 = Local1 }
            Local1 = Local2
        }
    }

    Method (DKNT, 0, NotSerialized)
    {
        If (XBEV ()) { DKWK () }
    }

    // Park task Arg0 so that its syscall, frame Arg1 with number Arg2, runs
    // again; with Arg3 nonzero it returns once barrier Arg3 is on disk.
    Method (DKPK, 4, NotSerialized)
    {
        XSTQ (Arg1 + 14 * 8, Arg2)
        XSTQ (Arg1 + 15 * 8, XVWD (Arg1 + 15 * 8, Ones) - 2)
        XSTQ (Arg0 + TSDW, Arg3)
        DKBK (Arg0)
    }
