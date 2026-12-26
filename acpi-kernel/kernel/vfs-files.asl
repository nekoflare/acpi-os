    // Disk-backed VFS nodes keep their mode and a shared page cache.
    Name (VNMD, 344) // Linux mode, or zero for synthetic nodes
    Name (VNCP, 352) // Allocated data capacity
    Name (VNRF, 360) // Open descriptions and working directories
    Name (VFRN, Zero)
    Name (TSWD, 720)
    Name (TSUM, 728) // Umask with bit 9 marking an explicit value

    Method (VMSK, 1, NotSerialized)
    {
        Local0 = XVWD (TGRL (Arg0) + TSUM, Ones)
        If (!Local0) { Return (0x12) } // 0022
        Return (Local0 & 0x1FF)
    }

    Method (VCWD, 1, NotSerialized)
    {
        Local0 = XVWD (TGRL (Arg0) + TSWD, Ones)
        If (!Local0) { Return (VROT) }
        Return (Local0)
    }

    Method (VMUT, 1, NotSerialized)
    {
        If (EXWR (Arg0)) { Return (One) }
        Local0 = XVWD (Arg0 + VNFS, Ones)
        // AML evaluates both operands of LAnd. Synthetic nodes have no ext4 volume.
        If (!Local0 || XVWD (Arg0 + VNTY, Ones) != 4) { Return (Zero) }
        Return (XVWD (Local0 + EXRW, Ones) != Zero)
    }

    Method (VREF, 1, NotSerialized)
    {
        // LAnd evaluates both operands, so a null node returns first.
        If (!Arg0) { Return (Zero) }
        If (XVWD (Arg0 + VNMD, Ones) || XVWD (Arg0 + VNPR, Ones))
        {
            XSTQ (Arg0 + VNRF, XVWD (Arg0 + VNRF, Ones) + One)
        }
    }

    Method (VREC, 1, NotSerialized)
    {
        If (!(XVWD (Arg0 + VNMD, Ones) || XVWD (Arg0 + VNPR, Ones)) ||
            XVWD (Arg0 + VNPA, Ones) ||
            XVWD (Arg0 + VNRF, Ones)) { Return (Zero) }
        VDIS (Arg0)
        Return (One)
    }

    Method (VDIS, 1, NotSerialized)
    {
        VTRN (Arg0)
        XSTQ (Arg0 + VNXT, VFRN)
        VFRN = Arg0
    }

    Method (VREL, 1, NotSerialized)
    {
        If (!Arg0) { Return (Zero) }
        If (XVWD (Arg0 + VNMD, Ones) || XVWD (Arg0 + VNPR, Ones))
        {
            XSTQ (Arg0 + VNRF, XVWD (Arg0 + VNRF, Ones) - One)
            VREC (Arg0)
        }
    }

    // Split the copied path at its final component. The caller resolves and
    // edits it in the same syscall, before UPTH can be reused.
    Name (VBNM, Zero)
    Name (VBLN, Zero)
    Name (VBTR, Zero)
    Method (VPAR, 4, NotSerialized)
    {
        Local0 = Arg2
        While (Local0 && XBYT (Arg1 + Local0 - One) == 0x2F) { Decrement (Local0) }
        VBTR = Local0 != Arg2
        If (!Local0) { Return (Zero - 16) }
        Local1 = Local0
        While (Local1 && XBYT (Arg1 + Local1 - One) != 0x2F) { Decrement (Local1) }
        VBNM = Arg1 + Local1
        VBLN = Local0 - Local1
        If (VBLN > 255) { Return (Zero - 36) }
        Local2 = VWAT (Arg0, Arg1, Local1, Arg3, Zero)
        If (Local2 >= Zero - 4095) { Return (Local2) }
        If (XVWD (Local2 + VNTY, Ones) != 4) { Return (Zero - 20) }
        Return (Local2)
    }

    Method (VCRE, 4, NotSerialized)
    {
        Local0 = UPAR (Arg0, Arg1, Arg2)
        If (Local0 == Zero - 16) { Return (Zero - 17) }
        If (Local0 >= Zero - 4095) { Return (Local0) }
        If (SHMT (VBNM, VBLN, ".") || SHMT (VBNM, VBLN, "..") ||
            VFIN (Local0, VBNM, VBLN)) { Return (Zero - 17) }
        If (VBTR && !(Arg3 & 0x4000)) { Return (Zero - 21) }
        If (!VMUT (Local0)) { Return (Zero - 30) }
        Local1 = 8
        If (Arg3 & 0x4000) { Local1 = 4 }
        Local2 = VNOD (Local0, VBNM, VBLN, Local1)
        If (!Local2) { Return (Zero - 12) }
        Local3 = EXCR (Local2, Arg3)
        If (Local3)
        {
            VDET (Local0, Local2)
            VDIS (Local2)
            Return (Local3)
        }
        Return (Local2)
    }

    // Create a symbolic link. The target is an opaque NUL-terminated string;
    // only the link path is resolved.
    Method (VSLK, 4, NotSerialized)
    {
        Local0 = Zero
        While (Local0 < 4096)
        {
            Local1 = UPHY (Arg0, Arg2 + Local0, Zero)
            If (!Local1) { Return (Zero - 14) }
            If (!XBYT (Local1)) { Break }
            Increment (Local0)
        }
        If (Local0 == 4096) { Return (Zero - 36) }
        If (!Local0) { Return (Zero - 2) }
        Local2 = UPAR (Arg0, Arg1, Arg3)
        If (Local2 == Zero - 16) { Return (Zero - 17) }
        If (Local2 >= Zero - 4095) { Return (Local2) }
        If (SHMT (VBNM, VBLN, ".") || SHMT (VBNM, VBLN, "..") ||
            VFIN (Local2, VBNM, VBLN)) { Return (Zero - 17) }
        If (VBTR) { Return (Zero - 21) }
        If (!VMUT (Local2)) { Return (Zero - 30) }
        Local3 = VNOD (Local2, VBNM, VBLN, 10)
        If (!Local3) { Return (Zero - 12) }
        Local4 = (Local0 + PGSZ - One) & ~(PGSZ - One)
        Local5 = VALL (Local4, WRIT)
        If (!Local5)
        {
            VDET (Local2, Local3)
            VDIS (Local3)
            Return (Zero - 12)
        }
        If (!UCPY (Arg0, Local5, Arg2, Local0))
        {
            VUNM (Local5, Local4)
            VDET (Local2, Local3)
            VDIS (Local3)
            Return (Zero - 14)
        }
        XSTQ (Local3 + VNDA, Local5)
        XSTQ (Local3 + VNCP, Local4)
        XSTQ (Local3 + VNSZ, Local0)
        Local4 = EXCR (Local3, 0xA1FF)
        If (Local4)
        {
            VDET (Local2, Local3)
            VDIS (Local3)
            Return (Local4)
        }
        Local4 = EXSV (Local3)
        If (Local4)
        {
            EXUL (Local2, Local3)
            VDEL (Local2, Local3)
            Return (Local4)
        }
        Return (Zero)
    }

    Method (VCHM, 2, NotSerialized)
    {
        EXVL = XVWD (Arg0 + VNFS, Ones)
        If (!EXVL) { Return (Zero - 30) } // EROFS
        If (!XVWD (EXVL + EXRW, Ones)) { Return (Zero - 30) }
        Local0 = EXIR (XVWD (Arg0 + VNFO, Ones))
        If (!Local0) { Return (Zero - 5) } // EIO
        Local1 = (ELWD (Local0, Zero, 2) & 0xF000) | (Arg1 & 0xFFF)
        EXLE (Local0, Zero, Local1, 2)
        If (!EXBW (EXIB, EXIN)) { Return (Zero - 5) }
        XSTQ (Arg0 + VNMD, Local1)
        If (!EXSY ()) { Return (Zero - 5) }
        Return (Zero)
    }

    Method (VUNL, 4, NotSerialized)
    {
        If (Arg3 & ~0x200) { Return (Zero - 22) }
        Local0 = UPAR (Arg0, Arg1, Arg2)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        If (SHMT (VBNM, VBLN, ".")) { Return (Zero - 22) }
        If (SHMT (VBNM, VBLN, "..")) { Return (Zero - 39) }
        Local2 = VFIN (Local0, VBNM, VBLN)
        If (!Local2) { Return (Zero - 2) }
        Local3 = XVWD (Local2 + VNTY, Ones) == 4
        If (Arg3 && !Local3) { Return (Zero - 20) }
        If (!Arg3 && Local3) { Return (Zero - 21) }
        If (VBTR && !Local3) { Return (Zero - 20) }
        If (!VMUT (Local0) || !XVWD (Local2 + VNFO, Ones)) { Return (Zero - 30) }
        If (XVWD (Local0 + VNFS, Ones) != XVWD (Local2 + VNFS, Ones)) { Return (Zero - 16) }
        If (Local3 && XVWD (Local2 + VNCH, Ones)) { Return (Zero - 39) }
        If (Local3 && XVWD (Local2 + VNRF, Ones)) { Return (Zero - 16) }
        EXVL = XVWD (Local2 + VNFS, Ones)
        // Fast symlink targets live in i_block, not an extent tree.
        If (!(XVWD (Local2 + VNTY, Ones) == 10 && XVWD (Local2 + VNSZ, Ones) < 60) &&
            EXEC (EXIR (XVWD (Local2 + VNFO, Ones))) == Ones) { Return (Zero - 95) }
        Local4 = VCMZ (Local2)
        If (Local4) { Return (Local4) }
        Local4 = EXUL (Local0, Local2)
        If (Local4) { Return (Local4) }
        Return (VDEL (Local0, Local2))
    }

    Method (VDET, 2, NotSerialized)
    {
        Local0 = Arg0 + VNCH
        While (XVWD (Local0, Ones) != Arg1) { Local0 = XVWD (Local0, Ones) + VNXT }
        XSTQ (Local0, XVWD (Arg1 + VNXT, Ones))
        XSTQ (Arg1 + VNPA, Zero)
    }

    // Free the on-disk inode once it has no name. Open descriptions keep
    // the anonymous file's cache alive until their last close.
    Method (VDEL, 2, NotSerialized)
    {
        EXDC (Arg1) // The inode is freed, so pending data has nowhere to go.
        XSTQ (Arg1 + VNVL, Zero) // and misses must not read it
        EXVL = XVWD (Arg1 + VNFS, Ones)
        Local0 = EXDL (XVWD (Arg1 + VNFO, Ones), XVWD (Arg1 + VNTY, Ones) == 4)
        XSTQ (Arg1 + VNFO, Zero)
        VDET (Arg0, Arg1)
        VREC (Arg1)
        If (!Local0) { Return (Zero - 5) }
        Return (Zero)
    }

    Method (VCHD, 2, NotSerialized)
    {
        Local0 = UENT (Arg0, Arg1, 0xFFFFFF9C)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        Return (VSWD (Arg0, Local0))
    }

    // fchdir: the directory an open descriptor names.
    Method (VFCD, 2, NotSerialized)
    {
        Local0 = UFDL (Arg0, Arg1 & 0xFFFFFFFF)
        If (!Local0) { Return (Zero - 9) } // EBADF
        Local0 = XVWD (Local0, Ones)
        If (SKLK (Local0) || Local0 == XADR (MFND)) { Return (Zero - 20) }
        Return (VSWD (Arg0, Local0))
    }

    Method (VSWD, 2, NotSerialized)
    {
        If (XVWD (Arg1 + VNTY, Ones) != 4) { Return (Zero - 20) } // ENOTDIR
        Local1 = VCWD (Arg0)
        VREF (Arg1)
        XSTQ (TGRL (Arg0) + TSWD, Arg1)
        VREL (Local1)
        Return (Zero)
    }

    // link and linkat. Each node is both a name and the page cache of its
    // inode, so a second name for an inode would cache a diverging copy.
    // The new name instead gets a fresh inode holding a copy of the data
    // and mode. Extractors (apk's tzdata aliases) and link-based lock files
    // only need the name to appear with the contents, or EEXIST.
    // Arg1/Arg2 old dirfd/path, Arg3/Arg4 new dirfd/path, Arg5 flags.
    Method (VLNK, 6, NotSerialized)
    {
        If (Arg5 & ~0x1400) { Return (Zero - 22) }
        Local0 = Zero
        If (Arg5 & 0x1000) // AT_EMPTY_PATH
        {
            Local1 = UPHY (Arg0, Arg2, Zero)
            If (!Local1) { Return (Zero - 14) }
            If (!XBYT (Local1))
            {
                Local1 = UFDL (Arg0, Arg1 & 0xFFFFFFFF)
                If (!Local1) { Return (Zero - 9) }
                Local0 = XVWD (Local1, Ones)
                If (SKLK (Local0) || Local0 == XADR (MFND)) { Return (Zero - 18) }
            }
        }
        If (!Local0)
        {
            Local1 = 2 // O_NOFOLLOW for the final component
            If (Arg5 & 0x400) { Local1 = Zero } // AT_SYMLINK_FOLLOW
            Local0 = UPRS (Arg0, Arg2, Arg1, Local1)
            If (Local0 >= Zero - 4095) { Return (Local0) }
        }
        Local6 = XVWD (Local0 + VNTY, Ones)
        If (Local6 == 4) { Return (Zero - 1) } // EPERM: directories
        If (Local6 != 8 && Local6 != 10) { Return (Zero - 1) }
        If (!XVWD (Local0 + VNFS, Ones) || !XVWD (Local0 + VNFO, Ones)) { Return (Zero - 18) } // EXDEV
        If (!XVWD (Local0 + VNPA, Ones)) { Return (Zero - 2) } // unlinked
        Local7 = XVWD (Local0 + VNMD, Ones) & 0xFFF
        If (Local6 == 10)
        {
            If (!XVWD (Local0 + VNDA, Ones))
            {
                EXVL = XVWD (Local0 + VNFS, Ones)
                If (!EXSL (Local0, XVWD (Local0 + VNFO, Ones))) { Return (Zero - 5) }
            }
            Local7 = 0x1FF
        }
        Local2 = UPAR (Arg0, Arg3, Arg4)
        If (Local2 == Zero - 16) { Return (Zero - 17) }
        If (Local2 >= Zero - 4095) { Return (Local2) }
        If (SHMT (VBNM, VBLN, ".") || SHMT (VBNM, VBLN, "..") ||
            VFIN (Local2, VBNM, VBLN)) { Return (Zero - 17) }
        If (VBTR) { Return (Zero - 2) }
        If (!VMUT (Local2)) { Return (Zero - 30) }
        If (XVWD (Local2 + VNFS, Ones) != XVWD (Local0 + VNFS, Ones)) { Return (Zero - 18) }
        Local5 = XVWD (Local0 + VNSZ, Ones)
        Local3 = VNOD (Local2, VBNM, VBLN, Local6)
        If (!Local3) { Return (Zero - 12) }
        If (Local6 == 10)
        {
            // As VSLK: the target string is written with the inode.
            Local4 = (Local5 + PGSZ - One) & ~(PGSZ - One)
            Local1 = VALL (Local4, WRIT)
            If (!Local1)
            {
                VDET (Local2, Local3)
                VDIS (Local3)
                Return (Zero - 12)
            }
            XMOV (Local1, XVWD (Local0 + VNDA, Ones), Local5)
            XSTQ (Local3 + VNDA, Local1)
            XSTQ (Local3 + VNCP, Local4)
            XSTQ (Local3 + VNSZ, Local5)
            Local4 = EXCR (Local3, 0xA000 | Local7)
            If (Local4)
            {
                VDET (Local2, Local3)
                VDIS (Local3)
                Return (Local4)
            }
            Local4 = EXSV (Local3)
            If (Local4)
            {
                EXUL (Local2, Local3)
                VDEL (Local2, Local3)
                Return (Local4)
            }
            Return (Zero)
        }
        Local4 = EXCR (Local3, 0x8000 | Local7)
        If (Local4)
        {
            VDET (Local2, Local3)
            VDIS (Local3)
            Return (Local4)
        }
        // From here the name exists; a failed copy unlinks it again.
        Local4 = Zero
        If (Local5)
        {
            If (!VGRW (Local3, Local5) || !EXDM (Local3, Zero, Zero)) { Local4 = Zero - 12 }
        }
        Local1 = Zero
        While (!Local4 && Local1 < Local5)
        {
            Local6 = Local5 - Local1
            If (Local6 > PGSZ) { Local6 = PGSZ }
            // The destination page goes dirty before the source page is
            // read, so populating the source cannot evict it.
            Local4 = VENS (Local3, Local1, Local6, One)
            If (Local4) { Break }
            EXDM (Local3, Local1 / PGSZ, Local1 / PGSZ + One)
            Local4 = VENS (Local0, Local1, Local6, Zero)
            If (Local4) { Break }
            XMOV (XVWD (Local3 + VNDA, Ones) + Local1,
                XVWD (Local0 + VNDA, Ones) + Local1, Local6)
            Local1 += Local6
        }
        If (Local4)
        {
            If (!EXUL (Local2, Local3)) { VDEL (Local2, Local3) }
            Return (Local4)
        }
        XSTQ (Local3 + VNSZ, Local5)
        Return (Zero)
    }

    // Build the absolute path of a vnode at the end of UPTH, NUL-terminated.
    // Return its first byte, or a negative errno.
    Method (VPTH, 1, NotSerialized)
    {
        Local0 = Arg0
        Local1 = XADR (UPTH)
        Local2 = Local1 + SizeOf (UPTH) - One
        Local3 = Local2
        XSTB (Local2, Zero)
        While (Local0 != VROT)
        {
            If (!XVWD (Local0 + VNPA, Ones)) { Return (Zero - 2) }
            Local4 = XVWD (Local0 + VNNL, Ones)
            If (Local2 - Local1 <= Local4) { Return (Zero - 36) }
            Local2 -= Local4
            XMOV (Local2, XVWD (Local0 + VNNA, Ones), Local4)
            Decrement (Local2)
            XSTB (Local2, 0x2F)
            Local0 = XVWD (Local0 + VNPA, Ones)
        }
        If (Local2 == Local3)
        {
            Decrement (Local2)
            XSTB (Local2, 0x2F)
        }
        Return (Local2)
    }

    Method (VGCD, 3, NotSerialized)
    {
        Local2 = VPTH (VCWD (Arg0))
        If (Local2 >= Zero - 4095) { Return (Local2) }
        Local3 = XADR (UPTH) + SizeOf (UPTH) - One
        Local4 = Local3 - Local2 + One
        If (Arg2 < Local4) { Return (Zero - 34) }
        If (!UCOP (Arg0, Arg1, Local2, Local4)) { Return (Zero - 14) }
        Return (Local4)
    }

    Method (VTRN, 1, NotSerialized)
    {
        EXDC (Arg0)
        If (XVWD (Arg0 + VNIN, Ones))
        {
            VCRL (Arg0)
            XSTQ (Arg0 + VNVL, Zero)
        }
        Else
        {
            Local0 = XVWD (Arg0 + VNCP, Ones)
            If (Local0) { VUNM (XVWD (Arg0 + VNDA, Ones), Local0) }
        }
        XSTQ (Arg0 + VNDA, Zero)
        XSTQ (Arg0 + VNCP, Zero)
        XSTQ (Arg0 + VNSZ, Zero)
    }

    Method (VGRW, 2, NotSerialized)
    {
        If (XVWD (Arg0 + VNIN, Ones)) { Return (VCGR (Arg0, Arg1)) }
        Local0 = XVWD (Arg0 + VNCP, Ones)
        If (Arg1 <= Local0) { Return (One) }
        Local1 = PGSZ
        If (Local0) { Local1 = Local0 * 2 }
        While (Local1 < Arg1) { Local1 *= 2 }
        Local2 = WRIT
        If (XNXE ()) { Local2 |= NOEX }
        Local3 = VALL (Local1, Local2)
        If (!Local3) { Return (Zero) }
        If (Local0)
        {
            Local4 = XVWD (Arg0 + VNDA, Ones)
            XMOV (Local3, Local4, XVWD (Arg0 + VNSZ, Ones))
            VUNM (Local4, Local0)
        }
        XSTQ (Arg0 + VNDA, Local3)
        XSTQ (Arg0 + VNCP, Local1)
        Return (One)
    }

    Method (VOWR, 4, NotSerialized)
    {
        Local0 = XVWD (Arg1, Ones)
        Local1 = XVWD (Arg1 + 40, Ones)
        If (!(Local1 & 3)) { Return (Zero - 9) }
        If (!Arg3) { Return (Zero) }
        // Linux writes regular files whole up to MAX_RW_COUNT, and programs
        // rely on it: Minecraft writes each screenshot PNG in one call and
        // ignores a short count, which a 64 KiB cap here cut off.
        If (Arg3 > 0x7FFFF000) { Arg3 = 0x7FFFF000 }
        If (!URNG (Arg0, Arg2, Arg3, Zero)) { Return (Zero - 14) }
        Local2 = XVWD (Arg1 + 8, Ones)
        Local3 = XVWD (Local0 + VNSZ, Ones)
        If (Local1 & 0x400) { Local2 = Local3 }
        If (Local2 > VFMX - Arg3) { Return (Zero - 27) }
        // ext4 could not write the file back past EXFX.
        Local5 = XVWD (Local0 + VNFS, Ones)
        If (Local5)
        {
            If (Local2 + Arg3 > EXFX (Local5)) { Return (Zero - 27) }
        }
        Local4 = Local2 + Arg3
        If (!VGRW (Local0, Local4)) { Return (Zero - 12) }
        // URNG has checked the source, so the copy below cannot fail and
        // leave unread pages that were skipped as about to be overwritten.
        Local5 = VENS (Local0, Local2, Arg3, One)
        If (Local5) { Return (Local5) }
        If (!UCPY (Arg0, XVWD (Local0 + VNDA, Ones) + Local2, Arg2, Arg3))
        {
            Return (Zero - 14)
        }
        If (Local4 > Local3) { XSTQ (Local0 + VNSZ, Local4) }
        XSTQ (Arg1 + 8, Local4)
        Return (Arg3)
    }

    Method (VREN, 5, NotSerialized)
    {
        Local0 = UPAR (Arg0, Arg1, Arg2)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        If (SHMT (VBNM, VBLN, ".") || SHMT (VBNM, VBLN, "..")) { Return (Zero - 16) }
        Local1 = VFIN (Local0, VBNM, VBLN)
        If (!Local1) { Return (Zero - 2) }
        Local2 = XVWD (Local1 + VNTY, Ones) == 4
        If (VBTR && !Local2) { Return (Zero - 20) }
        If (!VMUT (Local0) || !XVWD (Local1 + VNFO, Ones)) { Return (Zero - 30) }
        If (XVWD (Local0 + VNFS, Ones) != XVWD (Local1 + VNFS, Ones)) { Return (Zero - 16) }
        Local3 = UPAR (Arg0, Arg3, Arg4)
        If (Local3 >= Zero - 4095) { Return (Local3) }
        If (SHMT (VBNM, VBLN, ".") || SHMT (VBNM, VBLN, "..")) { Return (Zero - 16) }
        If (VBTR && !Local2) { Return (Zero - 20) }
        If (!VMUT (Local3)) { Return (Zero - 30) }
        If (XVWD (Local0 + VNFS, Ones) != XVWD (Local3 + VNFS, Ones)) { Return (Zero - 18) }
        Local4 = VFIN (Local3, VBNM, VBLN)
        If (Local4 == Local1) { Return (Zero) }
        If (Local2)
        {
            Local5 = Local3
            While (Local5 != VROT)
            {
                If (Local5 == Local1) { Return (Zero - 22) }
                Local5 = XVWD (Local5 + VNPA, Ones)
            }
        }
        If (Local4)
        {
            Local5 = XVWD (Local4 + VNTY, Ones) == 4
            If (Local2 && !Local5) { Return (Zero - 20) }
            If (!Local2 && Local5) { Return (Zero - 21) }
            If (!XVWD (Local4 + VNFO, Ones)) { Return (Zero - 30) }
            If (XVWD (Local3 + VNFS, Ones) != XVWD (Local4 + VNFS, Ones)) { Return (Zero - 16) }
            EXVL = XVWD (Local3 + VNFS, Ones)
            If (!(XVWD (Local4 + VNTY, Ones) == 10 && XVWD (Local4 + VNSZ, Ones) < 60) &&
                EXEC (EXIR (XVWD (Local4 + VNFO, Ones))) == Ones) { Return (Zero - 95) }
            If (Local5 && XVWD (Local4 + VNCH, Ones)) { Return (Zero - 39) }
            If (Local5 && XVWD (Local4 + VNRF, Ones)) { Return (Zero - 16) }
            Local5 = VCMZ (Local4)
            If (Local5) { Return (Local5) }
        }
        XSTQ (XADR (EXNM) + VNNA, VBNM)
        XSTQ (XADR (EXNM) + VNNL, VBLN)
        Local5 = EXRN (Local0, Local1, Local3, Local4)
        If (Local5) { Return (Local5) }
        Local5 = Zero
        If (Local4) { Local5 = VDEL (Local3, Local4) }
        VDET (Local0, Local1)
        XMOV (XVWD (Local1 + VNNA, Ones), VBNM, VBLN)
        XSTQ (Local1 + VNNL, VBLN)
        XSTQ (Local1 + VNPA, Local3)
        XSTQ (Local1 + VNXT, XVWD (Local3 + VNCH, Ones))
        XSTQ (Local3 + VNCH, Local1)
        Return (Local5)
    }

    Name (SFST, Buffer (120) {}) // Linux x86-64 struct statfs

    Method (SYFT, 4, NotSerialized)
    {
        If (Arg3)
        {
            Local0 = UFDL (Arg0, Arg1 & 0xFFFFFFFF)
            If (!Local0) { Return (Zero - 9) }
            Local0 = XVWD (Local0, Ones)
        }
        Else
        {
            Local0 = UENT (Arg0, Arg1, 0xFFFFFF9C)
            If (Local0 >= Zero - 4095) { Return (Local0) }
        }
        Local1 = XADR (SFST)
        XMOV (Local1, XADR (EXZR), SizeOf (SFST))
        Local2 = 0x01021994 // RAM filesystem
        Local3 = 0x21 // ST_VALID | ST_RDONLY
        If (!SKLK (Local0) && Local0 != XADR (MFND))
        {
            If (XVWD (Local0 + VNPR, Ones)) { Local2 = 0x9FA0 }
            Local4 = XVWD (Local0 + VNFS, Ones)
            If (Local4)
            {
                EXVL = Local4
                If (!EXRD (Zero, EXDB)) { Return (Zero - 5) }
                Local5 = EXDB + 1024
                Local6 = ELWD (Local5, 12, 4)
                Local7 = ELWD (Local5, 8, 4)
                XSTQ (Local1 + 16, XVWD (Local4 + EXBL, Ones))
                XSTQ (Local1 + 24, Local6)
                If (Local6 < Local7) { Local6 = Local7 }
                XSTQ (Local1 + 32, Local6 - Local7)
                XSTQ (Local1 + 40, XVWD (Local4 + EXIC, Ones))
                XSTQ (Local1 + 48, ELWD (Local5, 16, 4))
                XSTQ (Local1 + 56, XVWD (Local4, Ones))
                Local2 = 0xEF53
                If (XVWD (Local4 + EXRW, Ones)) { Local3 = 0x20 }
            }
        }
        XSTQ (Local1, Local2)
        XSTQ (Local1 + 8, PGSZ)
        XSTQ (Local1 + 64, 255)
        XSTQ (Local1 + 72, PGSZ)
        XSTQ (Local1 + 80, Local3)
        If (!UCOP (Arg0, Arg2, Local1, SizeOf (SFST))) { Return (Zero - 14) }
        Return (Zero)
    }

    // POSIX advisory record locks (fcntl F_GETLK/F_SETLK/F_SETLKW). Each
    // 40-byte entry holds the lock key, the owning process record, the
    // half-open byte range [start, end) with Ones meaning end of file, and
    // the type (0 read, 1 write). A process's own ranges never overlap.
    Name (RLMX, 128)
    Name (RLTB, Buffer (5120) {})
    Name (RLFB, Buffer (32) {}) // Linux x86-64 struct flock

    // Memfds share one node marker, so their description is the identity.
    Method (RLKY, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0, Ones)
        If (!Local0 || Local0 == XADR (MFND)) { Return (Arg0) }
        Return (Local0)
    }

    Method (RLCF, 5, NotSerialized)
    {
        Local0 = XADR (RLTB)
        Local1 = Zero
        While (Local1 < RLMX)
        {
            If (XVWD (Local0, Ones) == Arg0)
            {
                If (XVWD (Local0 + 8, Ones) != Arg1)
                {
                    If (XVWD (Local0 + 16, Ones) < Arg3)
                    {
                        If (Arg2 < XVWD (Local0 + 24, Ones))
                        {
                            If (Arg4 == One || XVWD (Local0 + 32, Ones) == One) { Return (Local0) }
                        }
                    }
                }
            }
            Local0 += 40
            Increment (Local1)
        }
        Return (Zero)
    }

    Method (RLFR, 0, NotSerialized)
    {
        Local0 = XADR (RLTB)
        Local1 = Zero
        Local2 = Zero
        While (Local1 < RLMX)
        {
            If (!XVWD (Local0, Ones)) { Increment (Local2) }
            Local0 += 40
            Increment (Local1)
        }
        Return (Local2)
    }

    Method (RLNW, 5, NotSerialized)
    {
        Local0 = XADR (RLTB)
        Local1 = Zero
        While (Local1 < RLMX)
        {
            If (!XVWD (Local0, Ones))
            {
                XSTQ (Local0 + 8, Arg1)
                XSTQ (Local0 + 16, Arg2)
                XSTQ (Local0 + 24, Arg3)
                XSTQ (Local0 + 32, Arg4)
                XSTQ (Local0, Arg0)
                Return (One)
            }
            Local0 += 40
            Increment (Local1)
        }
        Return (Zero)
    }

    // Remove [Arg2, Arg3) from the owner's locks, splitting a straddling range.
    Method (RLTR, 4, NotSerialized)
    {
        Local0 = XADR (RLTB)
        Local1 = Zero
        While (Local1 < RLMX)
        {
            If (XVWD (Local0, Ones) == Arg0)
            {
                If (XVWD (Local0 + 8, Ones) == Arg1)
                {
                    Local2 = XVWD (Local0 + 16, Ones)
                    Local3 = XVWD (Local0 + 24, Ones)
                    If (Local2 < Arg3)
                    {
                        If (Arg2 < Local3)
                        {
                            If (Local2 < Arg2)
                            {
                                If (Local3 > Arg3)
                                {
                                    RLNW (Arg0, Arg1, Arg3, Local3, XVWD (Local0 + 32, Ones))
                                }
                                XSTQ (Local0 + 24, Arg2)
                            }
                            ElseIf (Local3 > Arg3) { XSTQ (Local0 + 16, Arg3) }
                            Else { XSTQ (Local0, Zero) }
                        }
                    }
                }
            }
            Local0 += 40
            Increment (Local1)
        }
    }

    // Drop the owner's locks on one key, or on every key when Arg0 is zero.
    Method (RLRL, 2, NotSerialized)
    {
        Local0 = XADR (RLTB)
        Local1 = Zero
        While (Local1 < RLMX)
        {
            Local2 = XVWD (Local0, Ones)
            If (Local2)
            {
                If (XVWD (Local0 + 8, Ones) == Arg1)
                {
                    If (!Arg0 || Local2 == Arg0) { XSTQ (Local0, Zero) }
                }
            }
            Local0 += 40
            Increment (Local1)
        }
    }

    // Arg1 is the open description, Arg2 the command, Arg3 the user flock.
    // F_SETLKW reports a conflict as EAGAIN instead of sleeping.
    Method (RLSY, 4, NotSerialized)
    {
        Local0 = XADR (RLFB)
        If (!UCPY (Arg0, Local0, Arg3, 32)) { Return (Zero - 14) }
        Local1 = ELWD (Local0, Zero, 2)
        Local2 = ELWD (Local0, 2, 2)
        Local3 = XVWD (Local0 + 8, Ones)
        Local4 = XVWD (Local0 + 16, Ones)
        If (Local1 > 2) { Return (Zero - 22) }
        If (Local2 == One) { Local3 += XVWD (Arg1 + 8, Ones) }
        ElseIf (Local2 == 2)
        {
            Local5 = XVWD (Arg1, Ones)
            Local6 = XVWD (Arg1 + 24, Ones)
            If (Local5 != XADR (MFND))
            {
                If (XVWD (Local5 + VNMD, Ones)) { Local6 = XVWD (Local5 + VNSZ, Ones) }
            }
            Local3 += Local6
        }
        ElseIf (Local2) { Return (Zero - 22) }
        If (Local3 >> 63) { Return (Zero - 22) }
        If (!Local4) { Local5 = Ones }
        ElseIf (Local4 >> 63)
        {
            Local5 = Local3
            Local3 += Local4
            If (Local3 >> 63) { Return (Zero - 22) }
        }
        Else
        {
            Local5 = Local3 + Local4
            If (Local5 >> 63) { Return (Zero - 75) } // EOVERFLOW
        }
        Local6 = RLKY (Arg1)
        Local7 = XVWD (Arg0 + TSPR, Ones)
        If (Arg2 == 5) // F_GETLK
        {
            If (Local1 == 2) { Return (Zero - 22) }
            Local6 = RLCF (Local6, Local7, Local3, Local5, Local1)
            If (!Local6) { EXLE (Local0, Zero, 2, 2) }
            Else
            {
                EXLE (Local0, Zero, XVWD (Local6 + 32, Ones), 2)
                EXLE (Local0, 2, Zero, 2)
                Local3 = XVWD (Local6 + 16, Ones)
                XSTQ (Local0 + 8, Local3)
                Local5 = XVWD (Local6 + 24, Ones)
                If (Local5 == Ones) { XSTQ (Local0 + 16, Zero) }
                Else { XSTQ (Local0 + 16, Local5 - Local3) }
                Local5 = XVWD (Local6 + 8, Ones)
                Local4 = Zero
                If (Local5) { Local4 = XVWD (Local5 + PRID, Ones) }
                EXLE (Local0, 24, Local4, 4)
            }
            If (!UCOP (Arg0, Arg3, Local0, 32)) { Return (Zero - 14) }
            Return (Zero)
        }
        Local2 = XVWD (Arg1 + 40, Ones) & 3
        If (Local1 == Zero && Local2 == One) { Return (Zero - 9) }
        If (Local1 == One && !Local2) { Return (Zero - 9) }
        If (Local1 != 2)
        {
            If (RLCF (Local6, Local7, Local3, Local5, Local1)) { Return (Zero - 11) }
        }
        Local4 = 2
        If (Local1 == 2) { Local4 = One }
        If (RLFR () < Local4) { Return (Zero - 37) } // ENOLCK
        RLTR (Local6, Local7, Local3, Local5)
        If (Local1 != 2) { RLNW (Local6, Local7, Local3, Local5, Local1) }
        Return (Zero)
    }

    Method (FTZC, 2, NotSerialized)
    {
        Local0 = XADR (EXZR)
        While (Arg1)
        {
            Local1 = Arg1
            If (Local1 > 512) { Local1 = 512 }
            XMOV (Arg0, Local0, Local1)
            Arg0 += Local1
            Arg1 -= Local1
        }
    }

    // ftruncate for disk-backed and unlinked regular files. Cache bytes past
    // the size stay zero so later growth and tail-block writes expose zeros.
    Method (FTRN, 2, NotSerialized)
    {
        Local0 = XVWD (Arg0, Ones)
        If (SKLK (Local0)) { Return (Zero - 22) }
        If (!(XVWD (Arg0 + 40, Ones) & 3)) { Return (Zero - 22) }
        If (Arg1 >> 63) { Return (Zero - 22) }
        If (Arg1 > VFMX) { Return (Zero - 27) } // EFBIG
        Local1 = XVWD (Local0 + VNFS, Ones)
        If (Local1)
        {
            If (Arg1 > EXFX (Local1)) { Return (Zero - 27) }
        }
        If (!XVWD (Local0 + VNMD, Ones)) { Return (Zero - 22) }
        If (XVWD (Local0 + VNTY, Ones) != 8) { Return (Zero - 22) }
        Local1 = XVWD (Local0 + VNSZ, Ones)
        If (Arg1 == Local1) { Return (Zero) }
        Local2 = !XVWD (Local0 + VNPA, Ones)
        If (!Local2)
        {
            If (!EXWR (Local0)) { Return (Zero - 30) } // EROFS
            If (!Arg1) { Return (EXTR (Local0)) }
            // The disk catches up at writeback; see EXWB.
            If (!EXDM (Local0, Zero, Zero)) { Return (Zero - 12) }
        }
        If (!VGRW (Local0, Arg1)) { Return (Zero - 12) }
        If (Arg1 < Local1)
        {
            If (XVWD (Local0 + VNIN, Ones))
            {
                Local3 = VCZR (Local0, Arg1, Local1)
                If (Local3) { Return (Local3) }
            }
            Else { FTZC (XVWD (Local0 + VNDA, Ones) + Arg1, Local1 - Arg1) }
            // Cleared pages may still hold old bytes on disk if the file
            // grows again before writeback, so they are written too.
            If (!Local2) { EXDM (Local0, Arg1 / PGSZ, (Local1 + PGSZ - One) / PGSZ) }
        }
        XSTQ (Local0 + VNSZ, Arg1)
        Return (Zero)
    }
