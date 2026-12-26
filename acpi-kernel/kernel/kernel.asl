DefinitionBlock ("", "DSDT", 2, "AMLAOT", "ACPIKRNL", 1)
{
    External (XADR, MethodObj)
    External (XGDT, MethodObj)
    External (XIDT, MethodObj)
    External (XDWD, MethodObj)
    External (XFBQ, MethodObj)
    External (XPRW, MethodObj)
    External (XFBL, MethodObj)
    External (XFBM, MethodObj)
    External (XFBD, MethodObj)
    External (XFBX, MethodObj)
    External (XCNQ, MethodObj)
    External (XCNS, MethodObj)
    External (XAPC, MethodObj)
    External (XCPU, MethodObj)
    External (XCPD, MethodObj)
    External (XRNG, MethodObj)
    External (XCCH, MethodObj)
    External (XCFL, MethodObj)
    External (XCID, MethodObj)
    External (XFRQ, MethodObj)
    External (XTSC, MethodObj)
    External (XIDX, MethodObj)
    External (XFLT, MethodObj)
    External (XFRP, MethodObj)
    External (XSMP, MethodObj)
    External (XSCT, MethodObj)
    External (XSGO, MethodObj)
    External (XSTP, MethodObj)
    External (XSUL, MethodObj)
    External (XSLK, MethodObj)
    External (XLKP, MethodObj)
    External (XKGN, MethodObj)
    External (XMSR, MethodObj)
    External (XWAI, MethodObj)
    External (XBIN, MethodObj)
    External (XBPG, MethodObj)
    External (XBRD, MethodObj)
    External (XBWR, MethodObj)
    External (XBFL, MethodObj)
    External (XBFS, MethodObj)
    External (XBFC, MethodObj)
    External (XBEV, MethodObj)
    External (XBPL, MethodObj)
    External (XRUN, MethodObj)
    External (XIMG, MethodObj)
    External (XCPY, MethodObj)
    External (XMOV, MethodObj)
    External (XCSM, MethodObj)
    External (XBYT, MethodObj)
    External (XSTB, MethodObj)
    External (XLDQ, MethodObj)
    External (XSQW, MethodObj)
    External (XTRG, MethodObj)
    External (XBRK, MethodObj)
    External (XMEM, MethodObj)
    External (XMAP, MethodObj)
    External (XPBM, MethodObj)
    External (XPBX, MethodObj)
    External (XHPG, MethodObj)
    External (XPAL, MethodObj)
    External (XPFR, MethodObj)
    External (XPUS, MethodObj)
    External (XZFL, MethodObj)
    External (XZPG, MethodObj)
    External (XUEN, MethodObj)
    External (XULV, MethodObj)
    External (XSBL, MethodObj)
    External (XSBU, MethodObj)
    External (XSBN, MethodObj)
    External (XFFC, MethodObj)
    External (XWKA, MethodObj)
    External (XWKB, MethodObj)
    External (XWKT, MethodObj)
    External (XWKP, MethodObj)
    External (XWKQ, MethodObj)
    External (XWKD, MethodObj)
    External (XCR3, MethodObj)
    External (XCLR, MethodObj)
    External (XINV, MethodObj)
    External (XFLS, MethodObj)
    External (XTLB, MethodObj)
    External (XLPE, MethodObj)
    External (XLPA, MethodObj)
    External (XLPK, MethodObj)
    External (XLPS, MethodObj)
    External (XLPW, MethodObj)

    OperationRegion (COM1, SystemIO, 0x3F8, 8)
    Field (COM1, ByteAcc, NoLock, Preserve)
    {
        DATA, 8,
        IENA, 8,
        FIFO, 8,
        LINE, 8,
        MODE, 8,
        STAT, 8
    }

    OperationRegion (PIT0, SystemIO, 0x40, 4)
    Field (PIT0, ByteAcc, NoLock, Preserve)
    {
        PDAT, 8,
        Offset (3),
        PCMD, 8
    }

    OperationRegion (RTC0, SystemIO, 0x70, 2)
    Field (RTC0, ByteAcc, NoLock, Preserve)
    {
        RTCI, 8,
        RTCD, 8
    }

    OperationRegion (PICM, SystemIO, 0x21, 1)
    Field (PICM, ByteAcc, NoLock, Preserve) { MIMR, 8 }
    OperationRegion (PICS, SystemIO, 0xA1, 1)
    Field (PICS, ByteAcc, NoLock, Preserve) { SIMR, 8 }

    OperationRegion (PS2C, SystemIO, 0x60, 5)
    Field (PS2C, ByteAcc, NoLock, Preserve)
    {
        KDAT, 8,
        Offset (4),
        KSTA, 8
    }

    OperationRegion (VBIP, SystemIO, 0x1CE, 2)
    Field (VBIP, WordAcc, NoLock, Preserve) { VBIX, 16 }
    OperationRegion (VBDP, SystemIO, 0x1CF, 2)
    Field (VBDP, WordAcc, NoLock, Preserve) { VBDT, 16 }
    OperationRegion (PCIO, SystemIO, 0xCF8, 8)
    Field (PCIO, DWordAcc, NoLock, Preserve) { PCIX, 32, PCDT, 32 }

    Include ("font8x8.asl")
    Include ("virtio.asl")
    Include ("virtio-blk.asl")
    Include ("net-virtio.asl")
    Include ("virtio-gpu.asl")
    Include ("net-ip.asl")
    Include ("net-inet.asl")
    Include ("net-sock.asl")
    Include ("net-tcp.asl")
    Include ("net-if.asl")
    Include ("ext4.asl")
    Include ("ext4-write.asl")
    Include ("fstab.asl")
    Include ("vfs-files.asl")
    Include ("vfs-cache.asl")
    Include ("procfs.asl")
    Include ("vdso.asl")

    Name (HHDO, Zero)
    Name (IVEC, Zero)
    Name (SYEA, Zero)
    Name (TEXA, Zero)
    Name (TSTA, Zero)
    Name (SMTA, Zero)

    Name (FBAD, Zero)
    Name (FBPT, Zero)
    Name (FBPP, Zero)
    Name (FBFG, 16) // Palette index 16 selects the default white.
    Name (FBBG, Zero)
    Name (FBHI, Zero)
    Name (FBCL, Zero) // Packed foreground and background pixels
    Name (FESC, Zero)
    Name (FNUM, Zero)
    Name (FARG, Zero)
    Name (FCSI, Buffer (16) {})
    Name (FPAL, Package ()
    {
        0x000000, 0xAA0000, 0x00AA00, 0xAA5500,
        0x0000AA, 0xAA00AA, 0x00AAAA, 0xAAAAAA,
        0x555555, 0xFF5555, 0x55FF55, 0xFFFF55,
        0x5555FF, 0xFF55FF, 0x55FFFF, 0xFFFFFF,
        0xFFFFFF
    })
    Name (FBCS, Zero)
    Name (FBRS, Zero)
    Name (FBCX, Zero)
    Name (FBCY, Zero)
    Name (FBWD, Zero)
    Name (FBHT, Zero)
    Name (FBSZ, Zero)
    Name (FBRD, Zero)
    Name (FBGR, Zero)
    Name (FBBL, Zero)
    Name (FRSZ, Zero)
    Name (FGSZ, Zero)
    Name (FBSW, Zero)
    Name (FBVA, 0xFFFFFF0020000000)
    Name (FBYT, Zero) // Rows between scanout pages, including alignment padding
    Name (FBPG, Zero) // Scanout slot (1 or 2) the owner last flipped to, zero before flipping
    Name (FBPB, Zero) // VRAM page of slot 1: one when page zero can stay the console's
    Name (FBOW, Zero) // Open file description owning the visible desktop
    Name (FBCK, Zero) // Probe the display only once
    Name (FBRM, 64)
    Name (FBRL, Buffer (512) {}) // Up to 64 packed damage rectangles
    Name (FBRQ, Buffer (16) {}) // Pixel pointer and four 16-bit rectangle coordinates
    Name (FBIO, Buffer (4096) {})
    Name (FBVS, Buffer (160) {})
    Name (FBFS, Buffer (80) {})

    // Kernel virtual qword access. Native loads and stores replace a
    // per-call SystemMemory OperationRegion, which allocated two objects
    // and moved the value bit by bit on every access.
    Method (XVWD, 2, NotSerialized)
    {
        If (Arg1 == Ones) { Return (XLDQ (Arg0)) }
        XSQW (Arg0, Arg1)
        Return (Zero)
    }

    Method (XSTQ, 2, NotSerialized)
    {
        XSQW (Arg0, Arg1)
        Return (Zero)
    }
    Name (DEVN, Buffer () {0x64, 0x65, 0x76})
    Name (NULN, Buffer () {0x6E, 0x75, 0x6C, 0x6C})
    Name (NULD, Zero)
    // /dev/random and /dev/urandom read RDRAND (as getrandom does); /dev/zero
    // reads zeros. All three discard writes, like /dev/null. NSS (Firefox's
    // TLS) fails to initialize without /dev/urandom.
    Name (RNDN, Buffer () {0x72, 0x61, 0x6E, 0x64, 0x6F, 0x6D})
    Name (URNN, Buffer () {0x75, 0x72, 0x61, 0x6E, 0x64, 0x6F, 0x6D})
    Name (ZRON, Buffer () {0x7A, 0x65, 0x72, 0x6F})
    Name (RNDD, Zero)
    Name (URND, Zero)
    Name (ZROD, Zero)
    Name (ZBUF, Buffer (256) {})

    // One for the /dev nodes that are always readable and writable.
    Method (DVSP, 1, NotSerialized)
    {
        If (!Arg0) { Return (Zero) }
        If (Arg0 == NULD) { Return (One) }
        If (Arg0 == RNDD) { Return (One) }
        If (Arg0 == URND) { Return (One) }
        If (Arg0 == ZROD) { Return (One) }
        Return (Zero)
    }

    // read() from /dev/random, /dev/urandom or /dev/zero into user Arg1.
    Method (DVRD, 4, NotSerialized)
    {
        If (Arg3 > 0x7FFFF000) { Arg3 = 0x7FFFF000 }
        If (Arg0 != ZROD) { Return (SYGR (Arg1, Arg2, Arg3, Zero)) }
        If (!URNG (Arg1, Arg2, Arg3, WRIT)) { Return (Zero - 14) }
        Local0 = Zero
        While (Local0 < Arg3)
        {
            Local1 = Arg3 - Local0
            If (Local1 > SizeOf (ZBUF)) { Local1 = SizeOf (ZBUF) }
            If (!UCOP (Arg1, Arg2 + Local0, XADR (ZBUF), Local1)) { Return (Zero - 14) }
            Local0 += Local1
        }
        Return (Arg3)
    }
    Name (FBNM, Buffer () {0x66, 0x62, 0x30})

    Method (FINI, 0, NotSerialized)
    {
        FBAD = XFBQ (Zero)
        If (!FBAD) { Return (Zero) }
        FBCS = XFBQ (One) / 8
        Local0 = XFBQ (2)
        FBRS = Local0 / 16
        FBPT = XFBQ (3)
        FBPP = XFBQ (4)
        FBWD = XFBQ (One)
        FBHT = XFBQ (2)
        FBSZ = FBPT * FBHT
        FBRD = XFBQ (6)
        FBGR = XFBQ (7)
        FBBL = XFBQ (8)
        FRSZ = XFBQ (9)
        FGSZ = XFBQ (10)
        FBSW = XFBQ (11)
        FBCL = XFBQ (5)
        XFBL (FBAD, Zero, Local0 * FBPT)
        Return (One)
    }

    // Scale an 8-bit channel to the framebuffer's channel width, rounding to nearest.
    Method (FPCK, 3, NotSerialized)
    {
        Return ((((Arg0 * ((One << Arg1) - One)) + 127) / 255) << Arg2)
    }

    Method (XRGB, 1, NotSerialized)
    {
        If (!FBAD) { Return (Zero) }
        Return (FPCK ((Arg0 >> 16) & 0xFF, FRSZ, FBRD) |
            FPCK ((Arg0 >> 8) & 0xFF, FGSZ, FBGR) |
            FPCK (Arg0 & 0xFF, FBSW, FBBL))
    }

    // Draw one cell using the 8x8 bitmap with each scanline doubled.
    Method (FGLY, 1, NotSerialized)
    {
        Local0 = FBAD + FBCY * 16 * FBPT + FBCX * 8 * FBPP
        Local1 = XADR (FONT) + (Arg0 - 0x20) * 8
        Local2 = Zero
        While (Local2 < 8)
        {
            Local3 = XBYT (Local1 + Local2)
            XPRW (Local0, Local3, FBCL, FBPP)
            Local0 += FBPT
            XPRW (Local0, Local3, FBCL, FBPP)
            Local0 += FBPT
            Increment (Local2)
        }
    }

    Method (FLIN, 0, NotSerialized)
    {
        FBCX = Zero
        If (FBCY + One < FBRS)
        {
            Increment (FBCY)
        }
        Else
        {
            Local0 = FBPT * 16
            Local1 = (FBRS - One) * Local0
            XFBL (FBAD, FBAD + Local0, Local1)
            XFBL (FBAD + Local1, Zero, Local0)
            If (FBBG)
            {
                While (FBCX < FBCS)
                {
                    FGLY (0x20)
                    Increment (FBCX)
                }
                FBCX = Zero
            }
        }
    }

    // Values above the 16-color palette carry a tagged RGB value.
    Method (F256, 1, NotSerialized)
    {
        If (Arg0 < 16) { Return (Arg0) }
        If (Arg0 >= 232) { Return (0x1000000 | ((8 + (Arg0 - 232) * 10) * 0x010101)) }
        Local0 = Arg0 - 16
        Local1 = Zero
        Local2 = Zero
        While (Local2 < 3)
        {
            Divide (Local0, 6, Local3, Local0)
            If (Local3) { Local3 = 55 + 40 * Local3 }
            Local1 |= Local3 << (Local2 * 8)
            Increment (Local2)
        }
        Return (0x1000000 | Local1)
    }

    Method (FCOL, 1, NotSerialized)
    {
        If (Arg0 > 16) { Return (XRGB (Arg0)) }
        Return (XRGB (DerefOf (Index (FPAL, Arg0))))
    }

    Method (FSGR, 0, NotSerialized)
    {
        Local0 = Zero
        While (Local0 <= FNUM)
        {
            Local1 = DerefOf (Index (FCSI, Local0))
            If (!Local1)
            {
                FBFG = 16
                FBBG = Zero
                FBHI = Zero
            }
            ElseIf (Local1 == One) { FBHI = One }
            ElseIf (Local1 == 22) { FBHI = Zero }
            ElseIf (Local1 >= 30 && Local1 <= 37) { FBFG = Local1 - 30 }
            ElseIf (Local1 == 39) { FBFG = 16 }
            ElseIf (Local1 >= 40 && Local1 <= 47) { FBBG = Local1 - 40 }
            ElseIf (Local1 == 49) { FBBG = Zero }
            ElseIf (Local1 >= 90 && Local1 <= 97) { FBFG = Local1 - 82 }
            ElseIf (Local1 >= 100 && Local1 <= 107) { FBBG = Local1 - 92 }
            ElseIf (Local1 == 38 || Local1 == 48)
            {
                If (Local0 == FNUM) { Break }
                Increment (Local0)
                Local2 = DerefOf (Index (FCSI, Local0))
                If (Local2 == 5 && Local0 + One <= FNUM)
                {
                    Increment (Local0)
                    Local3 = F256 (DerefOf (Index (FCSI, Local0)))
                }
                ElseIf (Local2 == 2 && Local0 + 3 <= FNUM)
                {
                    Local3 = 0x1000000 |
                             (DerefOf (Index (FCSI, Local0 + One)) << 16) |
                             (DerefOf (Index (FCSI, Local0 + 2)) << 8) |
                             DerefOf (Index (FCSI, Local0 + 3))
                    Local0 += 3
                }
                Else { Break }
                If (Local1 == 38) { FBFG = Local3 }
                Else { FBBG = Local3 }
            }
            Increment (Local0)
        }
        Local0 = FBFG
        If (FBHI && Local0 < 8) { Local0 += 8 }
        FBCL = FCOL (Local0) | (FCOL (FBBG) << 32)
    }

    // Consume escape sequences on the framebuffer path only.
    Method (FANS, 1, NotSerialized)
    {
        If (Arg0 == 0x1B)
        {
            FESC = One
            Return (One)
        }
        If (FESC == One)
        {
            FESC = Zero
            If (Arg0 == 0x5B)
            {
                FESC = 2
                FNUM = Zero
                FARG = Zero
                Return (One)
            }
            Return (Zero)
        }
        If (!FESC) { Return (Zero) }
        If (Arg0 >= 0x40 && Arg0 <= 0x7E)
        {
            If (FESC == 2 && Arg0 == 0x6D)
            {
                Store (FARG, Index (FCSI, FNUM))
                FSGR ()
            }
            FESC = Zero
        }
        ElseIf (Arg0 < 0x20)
        {
            FESC = Zero
            Return (Zero)
        }
        ElseIf (FESC == 2)
        {
            If (Arg0 >= 0x30 && Arg0 <= 0x39)
            {
                FARG = FARG * 10 + Arg0 - 0x30
                If (FARG > 255) { FESC = 3 }
            }
            ElseIf (Arg0 == 0x3B && FNUM + One < SizeOf (FCSI))
            {
                Store (FARG, Index (FCSI, FNUM))
                Increment (FNUM)
                FARG = Zero
            }
            Else { FESC = 3 }
        }
        Return (One)
    }

    Method (FPUT, 1, NotSerialized)
    {
        If (!FBAD) { Return (Zero) }
        // A client that writes or flips the framebuffer owns the screen until
        // it closes it; console text then goes to the serial port only.
        If (FBOW) { Return (Zero) }
        If (FANS (Arg0)) { Return (One) }
        If (Arg0 == 0x0D)
        {
            FBCX = Zero
        }
        ElseIf (Arg0 == 0x0A)
        {
            FLIN ()
        }
        ElseIf (Arg0 == 8)
        {
            If (!FBCX && FBCY)
            {
                Decrement (FBCY)
                FBCX = FBCS
            }
            If (FBCX)
            {
                Decrement (FBCX)
                FGLY (0x20)
            }
        }
        ElseIf (Arg0 >= 0x20)
        {
            If (FBCX == FBCS) { FLIN () }
            Local0 = Arg0
            If (Local0 >= 0x7F) { Local0 = 0x3F }
            FGLY (Local0)
            Increment (FBCX)
        }
        Return (One)
    }

    Method (SPUT, 1, NotSerialized)
    {
        XCNS () // Queued task output goes first
        While (!(STAT & 0x20)) {}
        DATA = Arg0
    }

    Method (PUTC, 1, NotSerialized)
    {
        SPUT (Arg0)
        FPUT (Arg0)
    }

    Method (PUTT, 1, NotSerialized)
    {
        Local0 = Zero
        While (Local0 < SizeOf (Arg0))
        {
            PUTC (DerefOf (Index (Arg0, Local0)))
            Increment (Local0)
        }
    }

    Method (PUTS, 1, NotSerialized)
    {
        PUTT (Arg0)
        PUTC (0x0D)
        PUTC (0x0A)
    }

    Name (GDTA, Buffer (56) {})
    // Four bytes of padding align the hardware RSP0 field.
    Name (TSSA, Buffer (108) {})
    Name (IDTA, Buffer (4096) {})
    Name (GDTR, Buffer (10) {})
    Name (IDTR, Buffer (10) {})
    Name (CSLE, 0x08)
    Name (DSLE, 0x10)
    Name (UDSL, 0x1B)
    Name (UCSL, 0x23)
    Name (TRSL, 0x28)

    Method (SGDT, 0, Serialized)
    {
        CreateQWordField (GDTA, 8, CODE)
        CreateQWordField (GDTA, 16, DSEG)
        CODE = 0x00AF9A000000FFFF
        DSEG = 0x00CF92000000FFFF

        CreateQWordField (GDTA, 24, UDAT)
        CreateQWordField (GDTA, 32, UCOD)
        UDAT = 0x00CFF2000000FFFF
        UCOD = 0x00AFFA000000FFFF

        CreateQWordField (GDTA, 40, TSDL)
        CreateQWordField (GDTA, 48, TSDH)
        Local0 = XADR (TSSA) + 4
        TSDL = 103 | ((Local0 & 0xFFFFFF) << 16) | (0x89 << 40) |
            ((Local0 & 0xFF000000) << 32)
        TSDH = Local0 >> 32
        CreateWordField (TSSA, 106, IOPB)
        IOPB = 104

        CreateWordField (GDTR, Zero, GLIM)
        CreateQWordField (GDTR, 2, GBAS)
        GLIM = SizeOf (GDTA) - One
        GBAS = XADR (GDTA)
        XGDT (GDTR, CSLE, DSLE)
        XTRG (TRSL)
    }

    Method (SIDT, 0, Serialized)
    {
        Local0 = XADR (IDTA)
        Local1 = IVEC
        Local2 = Zero
        While (Local2 < 256)
        {
            // int3 and into may be used from ring 3, as on Linux.
            Local4 = 0x8E
            If (Local2 == 3 || Local2 == 4) { Local4 = 0xEE }
            Local3 = (Local1 & 0xFFFF) | (CSLE << 16) | (Local4 << 40) |
                ((Local1 & 0xFFFF0000) << 32)
            XVWD (Local0, Local3)
            XVWD (Local0 + 8, Local1 >> 32)
            Local0 += 16
            Local1 += 16
            Increment (Local2)
        }

        CreateWordField (IDTR, Zero, ILIM)
        CreateQWordField (IDTR, 2, IBAS)
        ILIM = SizeOf (IDTA) - One
        IBAS = XADR (IDTA)
        XIDT (IDTR)
    }

    Name (HEXD, "0123456789abcdef")
    Name (REGS, Package () {
        "R15", "R14", "R13", "R12", "R11", "R10", "R9", "R8",
        "RDI", "RSI", "RBP", "RBX", "RDX", "RCX", "RAX",
        "RIP", "CS", "RFLAGS", "RSP", "SS"
    })

    Method (GETR, 2, Serialized)
    {
        CreateQWordField (Arg0, Arg1 * 8, WORD)
        Return (WORD)
    }

    Method (PHEX, 1, NotSerialized)
    {
        Local0 = 64
        While (Local0)
        {
            Local0 -= 4
            Local1 = (Arg0 >> Local0) & 0xF
            PUTC (DerefOf (Index (HEXD, Local1)))
        }
    }

    Method (PNUM, 2, NotSerialized)
    {
        PUTT (Arg0)
        PHEX (Arg1)
    }

    // ACPI checksums are the sum of all bytes modulo 256.
    Method (CHKS, 2, NotSerialized)
    {
        If (Arg1 > (Ones - Arg0)) { Return (Zero) }
        Local0 = Zero
        Local1 = Zero
        While (Local0 < Arg1)
        {
            Local2 = XMEM (Arg0 + Local0, One)
            If (Local2 == Ones) { Return (Zero) }
            Local1 = (Local1 + Local2) & 0xFF
            Increment (Local0)
        }
        Return (Local1 == Zero)
    }

    // Verify an ACPI system description table and return its length.
    Method (SDTL, 3, NotSerialized)
    {
        If (XMEM (Arg0, 4) != Arg1) { Return (Zero) }
        Local0 = XMEM (Arg0 + 4, 4)
        If (Local0 == Ones || Local0 < Arg2) { Return (Zero) }
        If (!CHKS (Arg0, Local0)) { Return (Zero) }
        Return (Local0)
    }

    Method (PTXT, 2, NotSerialized)
    {
        Local0 = Zero
        While (Local0 < Arg1)
        {
            Local1 = XMEM (Arg0 + Local0, One)
            If (Local1 < 0x20 || Local1 > 0x7E) { Local1 = 0x2E }
            PUTC (Local1)
            Increment (Local0)
        }
    }

    Method (PTBL, 1, NotSerialized)
    {
        Local0 = XMEM (Arg0, 4)
        Local1 = XMEM (Arg0 + 4, 4)
        Local2 = 36
        If (Local0 == 0x53434146) { Local2 = 64 } // FACS
        If (Local0 == Ones || Local1 == Ones || Local1 < Local2 ||
            Local1 > (Ones - Arg0) || XMEM (Arg0 + Local2 - One, One) == Ones)
        {
            PNUM ("ACPI unreadable table at 0x", Arg0)
            PUTS ("")
            Return (Zero)
        }

        PUTT ("ACPI table ")
        PTXT (Arg0, 4)
        PNUM (" address=0x", Arg0)
        PNUM (" size=0x", Local1)
        If (Local2 == 64)
        {
            PNUM (" version=0x", XMEM (Arg0 + 32, One))
        }
        Else
        {
            PNUM (" revision=0x", XMEM (Arg0 + 8, One))
            PNUM (" checksum=0x", XMEM (Arg0 + 9, One))
            PUTT (" OEM ID=")
            PTXT (Arg0 + 10, 6)
            PUTT (" OEM table ID=")
            PTXT (Arg0 + 16, 8)
            PNUM (" OEM revision=0x", XMEM (Arg0 + 24, 4))
            PUTT (" creator ID=")
            PTXT (Arg0 + 28, 4)
            PNUM (" creator revision=0x", XMEM (Arg0 + 32, 4))
        }
        PUTS ("")
        Return (Local1)
    }

    // Prefer the 64-bit FADT pointer when the field is present and nonzero.
    Method (FREF, 5, NotSerialized)
    {
        Local0 = Zero
        If (Arg1 >= (Arg3 + 8)) { Local0 = XMEM (Arg0 + Arg3, 8) }
        If (Local0 == Zero && Arg1 >= (Arg2 + 4))
        {
            Local0 = XMEM (Arg0 + Arg2, 4)
        }
        If (Local0 == Zero) { Return (Zero) }
        If (XMEM (Local0, 4) != Arg4)
        {
            PNUM ("ACPI invalid FADT table reference at 0x", Local0)
            PUTS ("")
            Return (Zero)
        }
        Return (PTBL (Local0))
    }

    Method (PLAP, 4, NotSerialized)
    {
        PNUM (Arg0, Arg1)
        PNUM (" ACPI UID=0x", Arg2)
        PNUM (" flags=0x", Arg3)
        PUTS ("")
    }

    Method (MADT, 2, NotSerialized)
    {
        Local0 = 44
        Local1 = XMEM (Arg0 + 36, 4)
        While (Local0 < Arg1)
        {
            Local2 = Arg1 - Local0
            If (Local2 < 2) { Break }
            Local3 = Arg0 + Local0
            Local4 = XMEM (Local3, One)
            Local5 = XMEM (Local3 + One, One)
            If (Local5 < 2 || Local5 > Local2) { Break }
            If (Local4 == Zero)
            {
                If (Local5 < 8) { Break }
                PLAP ("LAPIC ID=0x", XMEM (Local3 + 3, One),
                    XMEM (Local3 + 2, One), XMEM (Local3 + 4, 4))
            }
            ElseIf (Local4 == One)
            {
                If (Local5 < 12) { Break }
                PNUM ("IOAPIC ID=0x", XMEM (Local3 + 2, One))
                PNUM (" address=0x", XMEM (Local3 + 4, 4))
                PNUM (" GSI base=0x", XMEM (Local3 + 8, 4))
                PUTS ("")
            }
            ElseIf (Local4 == 5)
            {
                If (Local5 < 12) { Break }
                Local1 = XMEM (Local3 + 4, 8)
            }
            ElseIf (Local4 == 9)
            {
                If (Local5 < 16) { Break }
                PLAP ("x2APIC ID=0x", XMEM (Local3 + 4, 4),
                    XMEM (Local3 + 12, 4), XMEM (Local3 + 8, 4))
            }
            Local0 += Local5
        }
        If (Local0 != Arg1)
        {
            PUTS ("ACPI MADT has a malformed entry")
            Return (Zero)
        }
        PNUM ("LAPIC address=0x", Local1)
        PUTS ("")
        TRDY = TMRS (Arg0, Arg1, Local1)
        If (!TRDY) { PUTS ("APIC timer setup failed") }
        Return (One)
    }

    Name (PIVC, 0x20)
    Name (LAVC, 0x21)
    Name (KBVC, 0x23)
    Name (MSVC, 0x24)
    Name (RSVC, 0x25)
    Name (MSBA, Zero)
    Name (MSRE, Zero)
    Name (MSFL, Zero)
    Name (MSRD, Zero)
    Name (KCFG, Zero)
    Name (SVEC, 0xFF)
    Name (IMSK, 0x10000)
    Name (IPOL, 0x2000)
    Name (ILVL, 0x8000)
    Name (LAVA, 0xFFFFFF0000000000)
    Name (IOVA, 0xFFFFFF0000001000)
    Name (X2EN, Zero)
    Name (PIBA, Zero)
    Name (PIRE, Zero)
    Name (PIFL, Zero)
    Name (ISFL, Zero)
    Name (KBBA, Zero)
    Name (KBRE, Zero)
    Name (KBFL, Zero)
    Name (KRDY, Zero)
    Name (TWAI, 1000000000)
    Name (TRDY, Zero)
    Name (TICK, Zero)

    Method (XNXE, 0, NotSerialized)
    {
        Return ((XMSR (0xC0000080, Ones) >> 11) & One) // EFER.NXE
    }

    // Map controller pages with the legacy uncacheable PAT selection.
    Method (MMIO, 2, NotSerialized)
    {
        Local0 = WRIT | 0x18
        If (XNXE ()) { Local0 |= NOEX }
        Return (VMAP (Arg0, Arg1, Local0))
    }

    Method (LREG, 2, NotSerialized)
    {
        If (X2EN) { Return (XMSR (0x800 + (Arg0 >> 4), Arg1)) }
        Return (XDWD (LAVA + Arg0, Arg1))
    }

    Method (LSET, 1, NotSerialized)
    {
        If (!XAPC ()) { Return (Zero) }
        Local0 = XMSR (0x1B, Ones)
        X2EN = Local0 & 0x400
        If (!X2EN)
        {
            If ((Local0 & PMSK) != Arg0 || !MMIO (LAVA, Arg0)) { Return (Zero) }
            If (!(Local0 & 0x800)) { XMSR (0x1B, Local0 | 0x800) }
        }

        // Quiesce local sources, then enable the LAPIC with a spurious vector.
        Local1 = (LREG (0x30, Ones) >> 16) & 0xFF
        LREG (0x320, IMSK | LAVC)
        LREG (0x380, Zero)
        LREG (0x350, IMSK)
        LREG (0x360, IMSK)
        LREG (0x370, IMSK | 0xFE)
        If (Local1 >= 4) { LREG (0x340, IMSK) } // Performance counter
        If (Local1 >= 5) { LREG (0x330, IMSK) } // Thermal
        If (Local1 >= 6) { LREG (0x2F0, IMSK) } // CMCI
        LREG (0x80, Zero)
        LREG (0xF0, 0x100 | SVEC)
        Return (One)
    }

    Method (IREG, 3, NotSerialized)
    {
        XDWD (Arg0, Arg1)
        Return (XDWD (Arg0 + 0x10, Arg2))
    }

    // Locate the ISA IRQ override, including its polarity and trigger mode.
    Method (ISOV, 3, NotSerialized)
    {
        ISFL = Zero
        Local0 = 44
        While (Local0 < Arg1)
        {
            Local1 = Arg0 + Local0
            If (XMEM (Local1, One) == 2 && XMEM (Local1 + One, One) >= 10 &&
                XMEM (Local1 + 2, One) == Zero && XMEM (Local1 + 3, One) == Arg2)
            {
                Local2 = XMEM (Local1 + 8, One) | (XMEM (Local1 + 9, One) << 8)
                If ((Local2 & ~0xF) || (Local2 & 3) == 2 || (Local2 & 0xC) == 8)
                {
                    Return (Ones)
                }
                If ((Local2 & 3) == 3) { ISFL |= IPOL }
                If ((Local2 & 0xC) == 0xC) { ISFL |= ILVL }
                Return (XMEM (Local1 + 4, 4))
            }
            Local0 += XMEM (Local1 + One, One)
        }
        Return (Arg2)
    }

    // Mask firmware routes and find the I/O APIC and pins covering the PIT, keyboard, and mouse GSIs.
    Method (ISET, 5, NotSerialized)
    {
        Local0 = 44
        While (Local0 < Arg1)
        {
            Local1 = Arg0 + Local0
            If (XMEM (Local1, One) == One)
            {
                Local2 = IOVA + XMEM (Local1 + 2, One) * PGSZ
                If (!MMIO (Local2, XMEM (Local1 + 4, 4))) { Return (Zero) }
                Local3 = (IREG (Local2, One, Ones) >> 16) & 0xFF
                If (Local3 >= 120) { Return (Zero) }
                Local4 = Zero
                While (Local4 <= Local3)
                {
                    IREG (Local2, 0x10 + 2 * Local4, IMSK)
                    Increment (Local4)
                }
                Local5 = XMEM (Local1 + 8, 4)
                If (Arg2 >= Local5 && Arg2 - Local5 <= Local3)
                {
                    If (PIBA) { Return (Zero) }
                    PIBA = Local2
                    PIRE = 0x10 + 2 * (Arg2 - Local5)
                }
                If (Arg3 >= Local5 && Arg3 - Local5 <= Local3)
                {
                    If (KBBA) { Return (Zero) }
                    KBBA = Local2
                    KBRE = 0x10 + 2 * (Arg3 - Local5)
                }
                If (Arg4 >= Local5 && Arg4 - Local5 <= Local3)
                {
                    If (MSBA) { Return (Zero) }
                    MSBA = Local2
                    MSRE = 0x10 + 2 * (Arg4 - Local5)
                }
            }
            Local0 += XMEM (Local1 + One, One)
        }
        Return (PIBA != Zero)
    }

    Name (KSNM, Buffer () {0x6B, 0x62, 0x64})
    Name (KSND, Zero)
    Name (KSOP, Zero) // One open file description owns raw input
    Name (KSBF, Buffer (512) {})
    Name (KSHD, Zero)
    Name (KSTL, Zero)
    Name (KSEX, Zero)

    // Set 1 byte plus an extended-key flag in bit 8. Pause is ignored.
    Method (KSIR, 1, NotSerialized)
    {
        If (KSKP) { Decrement (KSKP)
            Return (Zero) }
        If (Arg0 == 0xE1) { KSKP = 5
            KSEX = Zero
            Return (Zero) }
        If (Arg0 == 0xE0) { KSEX = One
            Return (Zero) }
        Local0 = (KSTL + 2) & 511
        If (Local0 == KSHD) { KSHD = (KSHD + 2) & 511 }
        XSTB (XADR (KSBF) + KSTL, Arg0)
        XSTB (XADR (KSBF) + KSTL + One, KSEX)
        KSTL = Local0
        KSEX = Zero
        Return (Zero)
    }

    Method (KSRD, 3, NotSerialized)
    {
        If (!Arg2) { Return (Zero) }
        If (Arg2 < 2) { Return (Zero - 22) }
        If (KSHD == KSTL) { Return (Zero - 11) } // EAGAIN
        If (!UCOP (Arg0, Arg1, XADR (KSBF) + KSHD, 2)) { Return (Zero - 14) }
        KSHD = (KSHD + 2) & 511
        Return (2)
    }

    Name (MSNM, Buffer () {0x6D, 0x6F, 0x75, 0x73, 0x65})
    Name (MSND, Zero)
    Name (MSOP, Zero)
    Name (MSBF, Buffer (512) {})
    Name (MSHD, Zero)
    Name (MSTL, Zero)
    Name (MSCT, Zero)
    Name (MSPH, Zero)
    Name (MSDX, Zero)
    Name (MSDY, Zero)
    Name (MSID, Zero) // PS/2 device ID: 0 plain, 3 IntelliMouse, 4 Explorer
    Name (MSXB, Zero) // Explorer side buttons 4 and 5, kept across scroll-only packets

    // Each record is signed LE16 dx, signed LE16 dy (down positive), a button
    // byte (bits 0-2 PS/2 left/right/middle, bits 3-4 side/extra), a signed
    // vertical wheel byte (up positive), a signed horizontal wheel byte
    // (right positive), and one reserved zero byte.
    Method (MSPK, 1, NotSerialized)
    {
        If (!MSCT)
        {
            If (!(Arg0 & 8)) { Return (Zero) }
            MSPH = Arg0
            MSCT = One
            Return (Zero)
        }
        If (MSCT == One)
        {
            MSDX = Arg0
            MSCT = 2
            Return (Zero)
        }
        If (MSCT == 2 && MSID)
        {
            MSDY = Arg0
            MSCT = 3
            Return (Zero)
        }
        Local1 = Arg0
        Local2 = Zero // vertical wheel, up positive
        Local3 = Zero // horizontal wheel, right positive
        If (MSCT == 3)
        {
            Local1 = MSDY
            If (MSID == 3)
            {
                Local2 = Zero - Arg0
                If (Arg0 & 0x80) { Local2 = 256 - Arg0 }
            }
            Else
            {
                // Same decoding as Linux psmouse IMEX: 6-bit scroll packets
                // carry bits 6/7, otherwise a 4-bit wheel plus side buttons.
                Local4 = Arg0 & 0xC0
                If (Local4 == 0x80) { Local2 = (Arg0 & 32) - (Arg0 & 31) }
                ElseIf (Local4 == 0x40) { Local3 = (Arg0 & 32) - (Arg0 & 31) }
                Else
                {
                    Local2 = (Arg0 & 8) - (Arg0 & 7)
                    MSXB = (Arg0 >> 4) & 3
                }
            }
        }
        MSCT = Zero
        If (!MSOP) { Return (Zero) }

        Local0 = MSDX
        If (MSPH & 0x10) { Local0 -= 256 }
        If (MSPH & 0x20) { Local1 -= 256 }
        If (MSPH & 0x40) { Local0 = Zero }
        If (MSPH & 0x80) { Local1 = Zero }
        Local4 = (MSTL + 8) & 511
        If (Local4 == MSHD) { MSHD = (MSHD + 8) & 511 }
        XSTQ (XADR (MSBF) + MSTL,
            (Local0 & 0xFFFF) | (((Zero - Local1) & 0xFFFF) << 16) |
            (((MSPH & 7) | (MSXB << 3)) << 32) | ((Local2 & 0xFF) << 40) |
            ((Local3 & 0xFF) << 48))
        MSTL = Local4
        Return (Zero)
    }

    Method (MSRR, 3, NotSerialized)
    {
        If (!Arg2) { Return (Zero) }
        If (Arg2 < 8) { Return (Zero - 22) }
        Local0 = (MSTL - MSHD) & 511
        If (!Local0) { Return (Zero - 11) }
        Local1 = Arg2 & ~7
        If (Local1 > Local0) { Local1 = Local0 }
        Local2 = 512 - MSHD
        If (Local2 > Local1) { Local2 = Local1 }
        If (!URNG (Arg0, Arg1, Local1, WRIT)) { Return (Zero - 14) }
        If (!UCOP (Arg0, Arg1, XADR (MSBF) + MSHD, Local2)) { Return (Zero - 14) }
        If (Local1 > Local2 &&
            !UCOP (Arg0, Arg1 + Local2, XADR (MSBF), Local1 - Local2))
        {
            Return (Zero - 14)
        }
        MSHD = (MSHD + Local1) & 511
        Return (Local1)
    }

    Name (KBUF, Buffer (128) {})
    Name (KBHD, Zero)
    Name (KBTL, Zero)
    Name (KEND, Zero) // End of input available to readers
    Name (KCAN, Zero) // Edit and echo lines for the interactive init process
    Name (KMOD, Zero)
    Name (KSKP, Zero)
    Name (KRHD, Zero)
    Name (KRTL, Zero)

    // US key maps for translated set 1 make codes through 0x3f.
    Name (KLOW, Buffer (64)
    {
        0x00, 0x00, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x30, 0x2D, 0x3D, 0x08, 0x00,
        0x71, 0x77, 0x65, 0x72, 0x74, 0x79, 0x75, 0x69, 0x6F, 0x70, 0x5B, 0x5D, 0x0A, 0x00, 0x61, 0x73,
        0x64, 0x66, 0x67, 0x68, 0x6A, 0x6B, 0x6C, 0x3B, 0x27, 0x60, 0x00, 0x5C, 0x7A, 0x78, 0x63, 0x76,
        0x62, 0x6E, 0x6D, 0x2C, 0x2E, 0x2F, 0x00, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
    })
    Name (KUPP, Buffer (64)
    {
        0x00, 0x00, 0x21, 0x40, 0x23, 0x24, 0x25, 0x5E, 0x26, 0x2A, 0x28, 0x29, 0x5F, 0x2B, 0x08, 0x00,
        0x51, 0x57, 0x45, 0x52, 0x54, 0x59, 0x55, 0x49, 0x4F, 0x50, 0x7B, 0x7D, 0x0A, 0x00, 0x41, 0x53,
        0x44, 0x46, 0x47, 0x48, 0x4A, 0x4B, 0x4C, 0x3A, 0x22, 0x7E, 0x00, 0x7C, 0x5A, 0x58, 0x43, 0x56,
        0x42, 0x4E, 0x4D, 0x3C, 0x3E, 0x3F, 0x00, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
    })

    // Bounded status waits are used only while programming the controller.
    Method (KBWT, 2, NotSerialized)
    {
        Local0 = 0x10000
        While (Local0)
        {
            If ((KSTA & Arg0) == Arg1) { Return (One) }
            Decrement (Local0)
        }
        Return (Zero)
    }

    Method (KBCM, 1, NotSerialized)
    {
        If (!KBWT (2, Zero)) { Return (Zero) }
        KSTA = Arg0
        Return (One)
    }

    Method (KBDT, 1, NotSerialized)
    {
        If (!KBWT (2, Zero)) { Return (Zero) }
        KDAT = Arg0
        Return (One)
    }

    Method (KBSC, 1, NotSerialized)
    {
        Local0 = 3
        While (Local0)
        {
            If (!KBDT (Arg0)) { Return (Zero) }
            If (!KBWT (One, One)) { Return (Zero) }
            Local1 = KDAT
            If (Local1 == 0xFA) { Return (One) } // ACK
            If (Local1 != 0xFE) { Return (Zero) } // RESEND
            Decrement (Local0)
        }
        Return (Zero)
    }

    Method (KSET, 1, NotSerialized)
    {
        If (!KBBA || (KBBA == PIBA && KBRE == PIRE)) { Return (Zero) }
        If (!KBCM (0xAD)) { Return (Zero) } // Disable first port
        If (!KBCM (0xA7)) { Return (Zero) } // Disable second port

        Local0 = 32
        While (Local0 && (KSTA & One))
        {
            Local1 = KDAT
            Decrement (Local0)
        }
        If (!Local0 || !KBCM (0x20)) { Return (Zero) } // Read config
        If (!KBWT (One, One)) { Return (Zero) }
        Local1 = (KDAT & ~0x53) | 0x20 // IRQs and translation off, second port disabled
        If (!KBCM (0x60)) { Return (Zero) }
        If (!KBDT (Local1)) { Return (Zero) }
        If (!KBCM (0xAE)) { Return (Zero) }
        If (!KBSC (0xF5)) { Return (Zero) } // Disable scanning
        If (!KBSC (0xF0)) { Return (Zero) } // Select scan code set
        If (!KBSC (2)) { Return (Zero) }
        If (!KBSC (0xF4)) { Return (Zero) } // Enable scanning

        IREG (KBBA, KBRE + One, Arg0 << 24)
        IREG (KBBA, KBRE, KBVC | KBFL)
        If (!KBCM (0x60) || !KBWT (2, Zero))
        {
            IREG (KBBA, KBRE, IMSK)
            Return (Zero)
        }
        KCFG = Local1 | 0x41 // Set 1 translation and first-port IRQ enabled
        KDAT = KCFG
        Return (One)
    }

    Method (MSSC, 1, NotSerialized)
    {
        Local0 = 3
        While (Local0)
        {
            If (!KBCM (0xD4) || !KBDT (Arg0)) { Return (Zero) }
            Local1 = 0x10000
            While (Local1)
            {
                Local2 = KSTA
                If ((Local2 & 0x21) == 0x21)
                {
                    Local3 = KDAT
                    If (Local2 & 0xC0) { Return (Zero) }
                    If (Local3 == 0xFA) { Return (One) }
                    If (Local3 != 0xFE) { Return (Zero) }
                    Break
                }
                If (Local2 & One) { KIRQ () }
                Decrement (Local1)
            }
            If (!Local1) { Return (Zero) }
            Decrement (Local0)
        }
        Return (Zero)
    }

    // Read one byte from the auxiliary port while it is polled during setup.
    Method (MSRB, 0, NotSerialized)
    {
        Local0 = 0x10000
        While (Local0)
        {
            Local1 = KSTA
            If ((Local1 & 0x21) == 0x21)
            {
                Local2 = KDAT
                If (Local1 & 0xC0) { Return (Ones) }
                Return (Local2)
            }
            If (Local1 & One) { KIRQ () }
            Decrement (Local0)
        }
        Return (Ones)
    }

    // Send a sample-rate knock sequence and return the reported device ID.
    Method (MSKN, 3, NotSerialized)
    {
        If (!MSSC (0xF3) || !MSSC (Arg0) || !MSSC (0xF3) || !MSSC (Arg1) ||
            !MSSC (0xF3) || !MSSC (Arg2) || !MSSC (0xF2)) { Return (Ones) }
        Return (MSRB ())
    }

    Method (MSST, 1, NotSerialized)
    {
        If (!MSBA || (MSBA == PIBA && MSRE == PIRE) ||
            (MSBA == KBBA && MSRE == KBRE)) { Return (Zero) }
        If (!KBCM (0xA8)) { Return (Zero) } // Enable auxiliary port
        If (!MSSC (0xF6)) { KBCM (0xA7)
            Return (Zero) }
        // IntelliMouse (ID 3) adds a wheel byte; Explorer (ID 4) adds side
        // buttons and horizontal scrolling. Fall back to 3-byte packets.
        MSID = Zero
        MSXB = Zero
        If (MSKN (200, 100, 80) == 3)
        {
            MSID = 3
            If (MSKN (200, 200, 80) == 4) { MSID = 4 }
        }
        If (MSID)
        {
            // Restore the default rate; a failure leaves the knocked mode intact.
            If (MSSC (0xF3)) { MSSC (100) }
            PNUM ("PS/2 mouse wheel ID=0x", MSID)
            PUTS ("")
        }
        If (MSSC (0xF4))
        {
            IREG (MSBA, MSRE + One, Arg0 << 24)
            IREG (MSBA, MSRE, MSVC | MSFL)
            If (KBCM (0x60) && KBDT ((KCFG & ~0x20) | 2)) { Return (One) }
            IREG (MSBA, MSRE, IMSK)
        }
        KBCM (0xA7)
        Return (Zero)
    }

    Method (KERS, 0, NotSerialized)
    {
        PUTC (8)
        SPUT (0x20)
        SPUT (8)
    }

    Method (KIRQ, 0, NotSerialized)
    {
        Local0 = KSTA
        If (!(Local0 & One)) { Return (Zero) }
        Local1 = KDAT
        If (Local0 & 0x20)
        {
            If (Local0 & 0xC0) { MSCT = Zero }
            ElseIf (MSRD) { MSPK (Local1) }
            Return (Zero)
        }
        If (Local0 & 0xC0) { Return (Zero) }

        If (KSOP) { Return (KSIR (Local1)) }

        If (KSKP)
        {
            Decrement (KSKP)
            Return (Zero)
        }
        If (Local1 == 0xE0) { KSKP = One
            Return (Zero) }
        If (Local1 == 0xE1) { KSKP = 5
            Return (Zero) }

        Local2 = Local1 & 0x7F
        If (Local2 == 0x2A || Local2 == 0x36)
        {
            Local3 = One
            If (Local2 == 0x36) { Local3 = 2 }
            If (Local1 & 0x80) { KMOD &= ~Local3 }
            Else { KMOD |= Local3 }
            Return (Zero)
        }
        If (Local1 & 0x80) { Return (Zero) }
        If (Local2 == 0x3A) { KMOD ^= 4
            Return (Zero) }
        If (Local2 >= 64) { Return (Zero) }

        Local3 = XBYT (XADR (KLOW) + Local2)
        Local4 = ((KMOD & 3) != Zero)
        If ((KMOD & 4) && Local3 >= 0x61 && Local3 <= 0x7A)
        {
            Local4 = !Local4
        }
        If (Local4) { Local3 = XBYT (XADR (KUPP) + Local2) }
        If (!Local3) { Return (Zero) }

        If (KCAN && Local3 == 8)
        {
            If (KBTL != KEND)
            {
                KBTL = (KBTL - One) & 127
                KERS ()
            }
            Return (Zero)
        }

        Local4 = (KBTL + One) & 127
        If (Local4 == KBHD) { Return (Zero) }
        // Keep room for Enter even when the editable input fills the ring.
        If (KCAN && Local3 != 0x0A && ((Local4 + One) & 127) == KBHD)
        {
            Return (Zero)
        }
        XSTB (XADR (KBUF) + KBTL, Local3)
        KBTL = Local4
        If (KCAN)
        {
            If (Local3 != 0x0A)
            {
                PUTC (Local3)
                Return (Zero)
            }
            PUTS ("")
        }
        KEND = KBTL
        Return (One)
    }

    // For level-triggered IRQs, finish the PIT assertion before LAPIC EOI.
    Method (PEOI, 0, NotSerialized)
    {
        If (PIFL & ILVL)
        {
            Local0 = 0x10000
            Local1 = Zero
            If (PIFL & IPOL) { Local1 = 0x80 }
            While (Local0)
            {
                PCMD = 0xE2 // Latch channel 0 status only.
                If ((PDAT & 0x80) == Local1) { Break }
                Decrement (Local0)
            }
            If (!Local0) { Return (Zero) }
        }
        LREG (0xB0, Zero)
        Return (One)
    }

    Name (CTMH, Zero)
    Name (TMBS, Zero) // TSC at timer startup
    Name (TMNS, Zero) // Last monotonic timestamp, protected by the scheduler lock

    Method (MNOW, 0, NotSerialized)
    {
        If (!CTMH || !TMBS) { Return (Zero) }
        Local0 = XTSC ()
        If (Local0 > TMBS)
        {
            Local0 -= TMBS
            // Convert calibrated TSC cycles to ns without scaling the full count.
            Local1 = (Local0 / CTMH) * 1000 + ((Local0 % CTMH) * 1000) / CTMH
            If (Local1 > TMNS) { TMNS = Local1 }
        }
        Return (TMNS)
    }

    Method (PCAL, 0, NotSerialized)
    {
        // PIT channel 0 mode 2, divisor 11932, roughly 100 Hz.
        // Use a square wave for level routes so deassertion can be observed.
        Local2 = 0x34
        If (PIFL & ILVL) { Local2 = 0x36 }
        PCMD = Local2
        PDAT = 0x9C
        PDAT = 0x2E
        IREG (PIBA, PIRE, PIVC | PIFL)
        If (XWAI (TWAI) != PIVC) { Return (Zero) }

        // Divide LAPIC clock by 16 and measure four PIT periods.
        LREG (0x3E0, 3)
        LREG (0x380, 0xFFFFFFFF)
        Local3 = XTSC ()
        Local0 = Zero
        While (Local0 < 4)
        {
            If (!PEOI ()) { Return (Zero) }
            If (XWAI (TWAI) != PIVC) { Return (Zero) }
            Increment (Local0)
        }
        // Four PIT periods at about 100 Hz give the TSC reference rate in MHz.
        CTMH = (XTSC () - Local3 + 20000) / 40000
        Local1 = LREG (0x390, Ones)
        If (!Local1 || Local1 == 0xFFFFFFFF) { Return (Zero) }
        Return ((0xFFFFFFFF - Local1 + 2) / 4)
    }

    // Count delivered LAPIC ticks and acknowledge any latched IRQ.
    Method (TACK, 1, NotSerialized)
    {
        If (Arg0 == LAVC)
        {
            If (XIDX () == Zero)
            {
                Increment (TICK)
                PCLK ()
                ITWK ()
                SWAK ()
                FXTO ()
                NTIK () // network timers only; frames arrive on NIVC
            }
        }
        Local0 = Zero
        Local1 = MSTL
        If (Arg0 == KBVC || Arg0 == MSVC) { Local0 = KIRQ () }
        If (Arg0 == NIVC) { NRXP () }
        If (Arg0 == DBVC)
        {
            XBPL ()
            DKNT ()
        }
        If (Arg0) { LREG (0xB0, Zero) }
        If (Local0) { KWAK () }
        // A partial PS/2 mouse packet cannot make a descriptor readable.
        If (Arg0 == KBVC || Local1 != MSTL) { PWAK (One, Zero) }
        ElseIf (Arg0 == LAVC && XIDX () == Zero)
        {
            // Readiness changes wake pollers directly; ticks only expire
            // deadlines, with a full recheck every 100 ms as a safety net.
            PWAK (!(TICK % 10), Zero)
        }
    }

    Method (TMRS, 3, NotSerialized)
    {
        If (!LSET (Arg2)) { Return (Zero) }
        If (XMEM (Arg0 + 40, 4) & One)
        {
            MIMR = 0xFF
            SIMR = 0xFF
        }
        Local0 = ISOV (Arg0, Arg1, Zero)
        PIFL = ISFL
        If (Local0 == Ones) { Return (Zero) }
        Local4 = ISOV (Arg0, Arg1, One)
        KBFL = ISFL
        Local5 = ISOV (Arg0, Arg1, 12)
        MSFL = ISFL
        If (!ISET (Arg0, Arg1, Local0, Local4, Local5)) { Return (Zero) }

        Local1 = LREG (0x20, Ones)
        If (!X2EN) { Local1 >>= 24 }
        If (Local1 >= 0xFF) { Return (Zero) }
        IREG (PIBA, PIRE + One, Local1 << 24)
        Local2 = PCAL ()
        IREG (PIBA, PIRE, IMSK | PIVC | PIFL)
        LREG (0xB0, Zero)
        LREG (0x380, Zero)
        If (!Local2) { Return (Zero) }
        // The PIT is the 10 ms calibration reference; schedule every 1 ms.
        Local4 = (Local2 + 5) / 10
        If (!Local4 || !CTMH) { Return (Zero) }
        XSCT (Local4, LAVA, X2EN)

        PNUM ("PIT routed through IOAPIC GSI=0x", Local0)
        PUTS ("")
        PNUM ("LAPIC timer calibrated ticks per PIT period=0x", Local2)
        PUTS ("")
        LREG (0x320, 0x20000 | LAVC)
        TMBS = XTSC ()
        LREG (0x380, Local4)

        While (TICK < 3)
        {
            Local3 = XWAI (TWAI)
            If (!Local3)
            {
                LREG (0x320, IMSK | LAVC)
                LREG (0x380, Zero)
                Return (Zero)
            }
            TACK (Local3)
        }
        PUTS ("LAPIC periodic timer delivered 3 interrupts")
        KRDY = KSET (Local1)
        If (KRDY)
        {
            PUTS ("PS/2 keyboard IRQ ready")
            MSRD = MSST (Local1)
        }
        If (MSRD) { PUTS ("PS/2 mouse IRQ ready") }
        If (!KRDY) { PUTS ("PS/2 keyboard unavailable") }
        Return (One)
    }

    Method (ACPI, 1, NotSerialized)
    {
        // Signatures are encoded as little-endian integers.
        If (XMEM (Arg0, 8) != 0x2052545020445352 || !CHKS (Arg0, 20))
        {
            PUTS ("ACPI RSDP missing or invalid")
            Return (Zero)
        }

        Local0 = Zero
        Local1 = Zero
        Local2 = 20
        Local3 = XMEM (Arg0 + 15, One)
        If (Local3 >= 2)
        {
            Local4 = XMEM (Arg0 + 20, 4)
            If (Local4 != Ones && Local4 >= 36 && CHKS (Arg0, Local4))
            {
                Local2 = Local4
                Local0 = XMEM (Arg0 + 24, 8)
                Local1 = SDTL (Local0, 0x54445358, 36) // XSDT
            }
        }
        PNUM ("ACPI table RSDP address=0x", Arg0)
        PNUM (" size=0x", Local2)
        PNUM (" revision=0x", Local3)
        PUTT (" OEM ID=")
        PTXT (Arg0 + 9, 6)
        PUTS ("")

        Local2 = 8
        If (Local1 < 36 || ((Local1 - 36) & 7))
        {
            Local0 = XMEM (Arg0 + 16, 4)
            Local1 = SDTL (Local0, 0x54445352, 36) // RSDT
            Local2 = 4
        }
        If (Local1 < 36 || ((Local1 - 36) & (Local2 - One)))
        {
            PUTS ("ACPI root table missing or invalid")
            Return (Zero)
        }

        PTBL (Local0)
        Local3 = 36
        Local6 = Zero
        Local7 = Zero
        While (Local3 < Local1)
        {
            Local4 = XMEM (Local0 + Local3, Local2)
            Local5 = PTBL (Local4)
            If (Local5)
            {
                If (XMEM (Local4, 4) == 0x50434146) // FACP (FADT)
                {
                    If (CHKS (Local4, Local5))
                    {
                        FREF (Local4, Local5, 36, 132, 0x53434146) // FACS
                        FREF (Local4, Local5, 40, 140, 0x54445344) // DSDT
                    }
                }
                ElseIf (Local7 == Zero)
                {
                    Local7 = SDTL (Local4, 0x43495041, 44) // APIC
                    If (Local7) { Local6 = Local4 }
                }
            }
            Local3 += Local2
        }
        If (Local7) { Return (MADT (Local6, Local7)) }
        PUTS ("ACPI MADT missing or invalid")
        Return (Zero)
    }

    Method (BRKP, 1, NotSerialized)
    {
        PUTS ("ASL breakpoint handler")
        Local0 = Zero
        While (Local0 < SizeOf (REGS))
        {
            PUTT (DerefOf (Index (REGS, Local0)))
            PUTT ("=0x")
            PHEX (GETR (Arg0, Local0))
            PUTC (0x0D)
            PUTC (0x0A)
            Increment (Local0)
        }
    }

    Name (PGSZ, 0x1000)
    Name (PTOT, Zero)

    Method (XPLK, 2, NotSerialized) { Return (XVWD (HHDO + Arg0, Arg1)) }

    // Allocate a physical page. Zero indicates exhaustion. The page allocator
    // is native (boot.c, under its own lock), so callers need not hold the
    // scheduler lock.
    Method (PALC, 0, NotSerialized) { Return (XPAL ()) }

    // Free pages: those the ASL never took, less what the kernel heap took.
    Method (PAVL, 0, NotSerialized)
    {
        Local0 = PTOT - XPUS ()
        Local1 = XHPG ()
        If (Local1 >= Local0) { Return (Zero) }
        Return (Local0 - Local1)
    }

    // The caller must own the page and return it exactly once.
    Method (PDEL, 1, NotSerialized) { XPFR (Arg0) }

    Name (PMSK, 0x000FFFFFFFFFF000)
    Name (PRES, One)
    Name (WRIT, 0x02)
    Name (USER, 0x04)
    Name (LARG, 0x80)
    Name (NOEX, 0x8000000000000000)
    // R/W, U/S, PWT, PCD, global and NX.
    Name (VFLG, 0x800000000000019E) // Includes the leaf PAT bit
    // Bit 9 is software-owned. On leaves it marks VALL pages, on branches our tables.
    Name (VOWN, 0x200)
    Name (UANO, 0x400) // Anonymous user leaf eligible for mprotect
    Name (KPGE, One) // Generation of shared upper-half PML4 entries

    Method (VPER, 2, NotSerialized)
    {
        Local0 = Arg1 & (WRIT | USER)
        Return (!(Arg0 & LARG) && (Arg0 & Local0) == Local0 &&
            (!(Arg0 & NOEX) || (Arg1 & NOEX)))
    }

    // Arguments are table virtual address, bit shift, virtual page and leaf entry.
    Method (VPTE, 4, NotSerialized)
    {
        Local0 = Arg0 + (((Arg2 >> Arg1) & 0x1FF) * 8)
        Local1 = XVWD (Local0, Ones)
        If (Arg1 == 12)
        {
            If (Local1 & PRES) { Return (Zero) }
            XVWD (Local0, Arg3)
            Return (One)
        }

        If (Local1 & PRES)
        {
            If (!VPER (Local1, Arg3)) { Return (Zero) }
            Return (VPTE (HHDO + (Local1 & PMSK), Arg1 - 9, Arg2, Arg3))
        }

        Local2 = XZPG ()
        If (!Local2) { Return (Zero) }
        Local3 = HHDO + Local2
        // Publish the new subtree only after the leaf has been installed.
        If (!VPTE (Local3, Arg1 - 9, Arg2, Arg3))
        {
            PDEL (Local2)
            Return (Zero)
        }

        // Allow either privilege and access mode at leaves in new tables.
        XVWD (Local0, Local2 | PRES | WRIT | USER | VOWN)
        If (Arg1 == 39 && (Arg2 >> 63)) { Increment (KPGE) }
        Return (One)
    }

    // Map one caller-owned physical page at a canonical virtual page address.
    Method (VMAP, 3, Serialized)
    {
        If ((Arg0 & (PGSZ - One)) || !Arg1 || (Arg1 & ~PMSK) ||
            (Arg2 & ~VFLG) || ((Arg2 & NOEX) && !XNXE ()))
        {
            Return (Zero)
        }
        Local0 = Arg0 >> 47
        If (Local0 != Zero && Local0 != 0x1FFFF) { Return (Zero) }

        Local1 = XCR3 ()
        If (!Local1) { Return (Zero) }
        VINI (HHDO + Local1)
        If (!VPTE (HHDO + Local1, 39, Arg0, Arg1 | Arg2 | PRES))
        {
            Return (Zero)
        }

        XINV (Arg0)
        If (Arg0 >> 63) { XKGN () } // The leaf may have replaced another mapping
        Return (One)
    }

    Name (VBEG, 0xFFFF800000000000)
    Name (VEND, 0xFFFFFF0000000000)
    // Anonymous kernel pages use the same write-back cache type as the direct map.
    Name (KAFL, 0x8000000000000102)

    // Snapshot inherited PML4 slots so neither allocation nor release
    // traverses bootloader tables or relies on their software bits.
    Name (VRDY, Zero)
    Name (VRS0, Zero)
    Name (VRS1, Zero)
    Name (VRS2, Zero)
    Name (VRS3, Zero)

    Method (VRBT, 2, NotSerialized)
    {
        Local0 = Zero
        Local1 = Zero
        While (Local1 < 64)
        {
            If (XVWD (Arg0 + (Arg1 + Local1) * 8, Ones))
            {
                Local0 |= One << Local1
            }
            Increment (Local1)
        }
        Return (Local0)
    }

    Method (VINI, 1, NotSerialized)
    {
        If (!VRDY)
        {
            VRS0 = VRBT (Arg0, 256)
            VRS1 = VRBT (Arg0, 320)
            VRS2 = VRBT (Arg0, 384)
            VRS3 = VRBT (Arg0, 448)
            VRDY = One
        }
    }

    Method (VRSV, 1, NotSerialized)
    {
        Local0 = (Arg0 >> 39) & 0xFF
        Local1 = One << (Local0 & 63)
        If (Local0 < 64) { Return (VRS0 & Local1) }
        If (Local0 < 128) { Return (VRS1 & Local1) }
        If (Local0 < 192) { Return (VRS2 & Local1) }
        Return (VRS3 & Local1)
    }

    // Report the size of the block covering this address, with PRES if
    // unavailable and VOWN if it is a present anonymous leaf.
    Method (VPRB, 3, NotSerialized)
    {
        If (VRSV (Arg1)) { Return ((One << 39) | PRES) }
        Local0 = Arg0
        Local1 = 39
        While (One)
        {
            Local2 = XVWD (Local0 + (((Arg1 >> Local1) & 0x1FF) * 8), Ones)
            Local3 = One << Local1
            If (!Local2) { Return (Local3) }
            If (Local1 == 12)
            {
                If (Local2 & PRES) { Return (Local3 | PRES | (Local2 & VOWN)) }
                Return (Local3 | PRES)
            }
            If (!(Local2 & PRES) || !VPER (Local2, Arg2))
            {
                Return (Local3 | PRES)
            }
            Local0 = HHDO + (Local2 & PMSK)
            Local1 -= 9
        }
        Return (Zero)
    }

    // Find the highest contiguous hole, skipping entire absent or blocked subtrees.
    Method (VFND, 3, NotSerialized)
    {
        Local0 = VEND
        Local1 = VEND
        While (Local0 > VBEG)
        {
            Local2 = VPRB (Arg0, Local0 - One, Arg2)
            Local3 = Local2 & PMSK
            Local0 = (Local0 - One) & ~(Local3 - One)
            If (Local2 & PRES) { Local1 = Local0 }
            If (Local1 - Local0 >= Arg1) { Return (Local1 - Arg1) }
        }
        Return (Zero)
    }

    // Remove a known anonymous leaf and reclaim any now-empty kernel tables.
    Method (VRMV, 4, NotSerialized)
    {
        Local0 = Arg0 + (((Arg2 >> Arg1) & 0x1FF) * 8)
        Local1 = XVWD (Local0, Ones)
        Local2 = Local1 & PMSK
        If (Arg1 != 12)
        {
            Local3 = HHDO + Local2
            VRMV (Local3, Arg1 - 9, Arg2, Arg3)
            If (!(Local1 & VOWN)) { Return (Zero) }
            Local4 = Local3 + PGSZ
            While (Local3 < Local4)
            {
                If (XVWD (Local3, Ones)) { Return (Zero) }
                Local3 += 8
            }
        }

        XVWD (Local0, Zero)
        If (Arg1 == 39 && (Arg2 >> 63)) { Increment (KPGE) }
        XINV (Arg2)
        If (Arg2 >> 63) { XKGN () } // Other CPUs flush on their next lock
        If (Arg1 != 12 || Arg3) { PDEL (Local2) }
        Return (One)
    }

    // Allocate zeroed anonymous backing for Length bytes and return its virtual base.
    Method (VALL, 2, Serialized)
    {
        If (!Arg0 || Arg0 > (VEND - VBEG) || (Arg1 & ~KAFL) ||
            ((Arg1 & NOEX) && !XNXE ()))
        {
            Return (Zero)
        }
        Local0 = XCR3 ()
        If (!Local0) { Return (Zero) }
        Local0 += HHDO
        VINI (Local0)
        Local1 = (Arg0 + PGSZ - One) & ~(PGSZ - One)
        Local2 = VFND (Local0, Local1, Arg1)
        If (!Local2) { Return (Zero) }

        Local3 = Local2
        Local4 = Local2 + Local1
        While (Local3 < Local4)
        {
            Local5 = PALC ()
            If (!Local5) { Break }
            XCLR (HHDO + Local5)
            If (!VPTE (Local0, 39, Local3, Local5 | Arg1 | PRES | VOWN))
            {
                PDEL (Local5)
                Break
            }
            XINV (Local3)
            Local3 += PGSZ
        }
        If (Local3 == Local4) { Return (Local2) }

        While (Local3 > Local2)
        {
            Local3 -= PGSZ
            VRMV (Local0, 39, Local3, One)
        }
        Return (Zero)
    }

    // As with munmap, the start must be aligned and the length rounds up.
    Method (VUNM, 2, Serialized)
    {
        If (Arg0 < VBEG || Arg0 >= VEND || (Arg0 & (PGSZ - One)) ||
            !Arg1 || Arg1 > (VEND - Arg0))
        {
            Return (Zero)
        }
        Local0 = XCR3 ()
        If (!Local0) { Return (Zero) }
        Local0 += HHDO
        VINI (Local0)
        Local1 = Arg0 + ((Arg1 + PGSZ - One) & ~(PGSZ - One))

        // Validate the full interval before changing any mappings.
        Local2 = Arg0
        While (Local2 < Local1)
        {
            Local3 = VPRB (Local0, Local2, NOEX)
            If ((Local3 & (PRES | VOWN)) != (PRES | VOWN)) { Return (Zero) }
            Local2 += PGSZ
        }
        While (Local1 > Arg0)
        {
            Local1 -= PGSZ
            VRMV (Local0, 39, Local1, One)
        }
        Return (One)
    }

    // Expose only one free frame and verify that a failed allocation returns it.
    Method (VRTX, 0, NotSerialized)
    {
        Local0 = PALC ()
        If (!Local0) { Return (Zero) }
        // Blocking also hides the free list, so the page freed here is the
        // only one left.
        Local1 = XPBX (One)
        PDEL (Local0)

        Local4 = VALL (2 * PGSZ, WRIT)
        Local5 = PALC ()
        XPBX (Local1)
        If (Local5) { PDEL (Local5) }
        Return (!Local4 && Local5 == Local0)
    }

    Method (VRTS, 0, NotSerialized)
    {
        If (VALL (Zero, WRIT) || VALL (PGSZ, USER) || VALL (Ones, WRIT))
        {
            Return (Zero)
        }
        Local0 = VALL (PGSZ + One, WRIT)
        If (!Local0) { Return (Zero) }
        Local1 = VALL (One, WRIT)
        If (!Local1 || (Local1 >= Local0 && Local1 < Local0 + 2 * PGSZ))
        {
            Return (Zero)
        }
        If (!VRTX ()) { Return (Zero) }
        If (XVWD (Local0, Ones) || XVWD (Local0 + PGSZ, Ones)) { Return (Zero) }
        XVWD (Local0, 0x1234)
        XVWD (Local0 + PGSZ, 0x5678)
        If (XVWD (Local0, Ones) != 0x1234 || XVWD (Local0 + PGSZ, Ones) != 0x5678 ||
            VUNM (Local0 + One, One) || XVWD (Local0, Ones) != 0x1234)
        {
            Return (Zero)
        }
        If (!VUNM (Local0, PGSZ + One)) { Return (Zero) }
        If (VUNM (Local0, PGSZ)) { Return (Zero) }

        Local2 = VALL (2 * PGSZ, WRIT)
        If (Local2 != Local0) { Return (Zero) }
        If (XVWD (Local2, Ones) || XVWD (Local2 + PGSZ, Ones)) { Return (Zero) }
        If (!VUNM (Local2, 2 * PGSZ)) { Return (Zero) }
        Return (VUNM (Local1, One))
    }

    Method (VTST, 0, NotSerialized)
    {
        Local0 = PALC ()
        If (!Local0) { Return (Zero) }
        Local1 = 0x0000400000000000
        If (VMAP (Local1 + One, Local0, WRIT) ||
            VMAP (0x0000800000000000, Local0, WRIT) ||
            VMAP (Local1, Local0 + One, WRIT) || VMAP (Local1, Zero, WRIT) ||
            VMAP (HHDO + Local0, Local0, WRIT) || VMAP (Local1, Local0, One))
        {
            Return (Zero)
        }
        If (!VMAP (Local1, Local0, WRIT))
        {
            PDEL (Local0)
            Return (Zero)
        }

        Local2 = Local1 + PGSZ
        Local3 = USER
        If (XNXE ()) { Local3 |= NOEX }
        If (VMAP (Local1, Local0, Local3) || !VMAP (Local2, Local0, Local3))
        {
            Return (Zero)
        }

        // Verify the leaf flags and user access through every ancestor.
        Local4 = HHDO + XCR3 ()
        Local5 = 39
        While (Local5 > 12)
        {
            Local6 = XVWD (Local4 + (((Local2 >> Local5) & 0x1FF) * 8), Ones)
            If ((Local6 & (PRES | USER)) != (PRES | USER)) { Return (Zero) }
            Local4 = HHDO + (Local6 & PMSK)
            Local5 -= 9
        }
        Local6 = XVWD (Local4 + (((Local2 >> 12) & 0x1FF) * 8), Ones)
        If (Local6 != (Local0 | Local3 | PRES)) { Return (Zero) }
        Local6 = XVWD (Local4 + (((Local1 >> 12) & 0x1FF) * 8), Ones)
        If (Local6 != (Local0 | WRIT | PRES)) { Return (Zero) }

        XVWD (Local1, Zero)
        If (XSTQ (Local1, Ones) || XVWD (Local1, Ones) != Ones) { Return (Zero) }
        XVWD (Local1, 0x0123456789ABCDEF)
        If (XPLK (Local0, Ones) != 0x0123456789ABCDEF) { Return (Zero) }
        XPLK (Local0, 0xFEDCBA9876543210)
        Local7 = (XVWD (Local2, Ones) == 0xFEDCBA9876543210)
        Local4 = HHDO + XCR3 ()
        VRMV (Local4, 39, Local2, Zero)
        VRMV (Local4, 39, Local1, One)
        Return (Local7)
    }

    // Indexed by the Limine memory map type.
    Name (MTYP, Package ()
    {
        "Usable", "Reserved", "ACPI Reclaimable", "ACPI NVS",
        "Bad Memory", "Bootloader Reclaimable", "Executable and Modules",
        "Framebuffer", "Reserved Mapped"
    })

    Method (PMAP, 0, NotSerialized)
    {
        PUTS ("Limine memory map")
        Local0 = Zero
        Local1 = XMAP (Local0, 4)
        While (Local1 != Ones)
        {
            Local2 = XMAP (Local0, Zero)
            If (Local2) { PTOT += (XMAP (Local0, One) - Local2) / PGSZ }
            PNUM ("Memory base=0x", XMAP (Local0, 2))
            PNUM (" length=0x", XMAP (Local0, 3))
            PUTT (" type=")
            If (Local1 < SizeOf (MTYP))
            {
                PUTS (DerefOf (Index (MTYP, Local1)))
            }
            Else
            {
                PUTS ("Unknown")
            }
            Increment (Local0)
            Local1 = XMAP (Local0, 4)
        }
    }

    Method (PTST, 0, NotSerialized)
    {
        Local0 = PALC ()
        Local1 = PALC ()
        If (!Local0 || !Local1 || Local0 == Local1 ||
            (Local0 & (PGSZ - One)) || (Local1 & (PGSZ - One)))
        {
            Return (Zero)
        }
        PNUM ("ASL page 1 physical=0x", Local0)
        PUTS ("")
        PNUM ("ASL page 2 physical=0x", Local1)
        PUTS ("")
        PDEL (Local0)
        PDEL (Local1)
        Local2 = PALC ()
        Local3 = PALC ()
        If (Local2 != Local1 || Local3 != Local0) { Return (Zero) }
        PDEL (Local3)
        PDEL (Local2)
        Return (One)
    }

    Name (SQHD, Zero)
    Name (SQTL, Zero)
    Name (SACT, Zero) // Tasks executing outside the scheduler lock
    Name (SIDL, Zero) // Idle CPUs that have not been sent a wake IPI
    Name (SIDS, Buffer (64 * 8) {}) // LAPIC IDs by CPU index (ACPI_MAX_CPUS)
    Name (TSIZ, 0x6000)
    // Task record: next pointer, saved frame pointer, entry argument.
    Name (TSFR, 8)
    Name (TSAR, 16)
    Name (TSUL, 24) // Physical address of the task's user range list
    Name (TSCR, 32) // Physical address of its private PML4, or zero
    Name (UPID, One) // Boot PID, including the legacy PID 0 init mode
    Name (PNID, 2)
    Name (PRHD, Zero)
    Name (PRTK, 8)  // Live task pointer, or zero for a zombie
    Name (PRID, 16)
    Name (PRPA, 24) // Parent process record
    Name (PRST, 32) // Encoded wait status
    Name (PRWT, 40) // Blocked in wait4
    Name (PRIT, 48) // ITIMER_REAL deadline in ns, zero when disarmed
    Name (PRIR, 56) // ITIMER_REAL interval in ns
    // Job control, past the end of the argv area (see PRXV in procfs.asl).
    Name (PRPG, 4048) // Process group ID
    Name (PRSI, 4056) // Session ID
    // Job state: JCSB while stopped, with the stop signal in bits 8-15;
    // JCRS and JCRC hold a stop or continue that wait has not yet reported.
    Name (PRJS, 4064)
    Name (JCSB, One)
    Name (JCRS, 0x10000)
    Name (JCRC, 0x20000)
    Name (JCSM, 0x3C0000) // Pending SIGSTOP, SIGTSTP, SIGTTIN and SIGTTOU
    Name (ITNX, Ones) // Earliest deadline to check on the BSP
    Name (ITBF, Buffer (32) {}) // Linux x86-64 struct itimerval
    Name (UPNM, Zero) // Boot module basename
    Name (TSFS, 40) // User FS base
    // User GS base (ARCH_SET_GS; wasm2c's "segue" in Firefox's RLBox
    // libraries). It goes into IA32_KERNEL_GS_BASE before dispatch, and the
    // ring-3 return's swapgs makes it the live GS base.
    Name (TSGS, 848)
    // epoll_pwait and ppoll install a temporary signal mask, as Linux's
    // TIF_RESTORE_SIGMASK: TSSM keeps the caller's mask while TSSF is set.
    // A signal frame built meanwhile records TSSM, so sigreturn restores it;
    // otherwise SGDL restores it before the task returns to user mode.
    Name (TSSM, 856)
    Name (TSSF, 864)
    Name (TSST, 872) // Parked because its process is stopped; JCCN requeues it.
    Name (TSRM, 880) // On SLHD: the relative sleep's rem address for SGWK, or zero
    Name (TSFX, 0x1000) // Page-aligned XSAVE or FXSAVE area
    Name (TSPR, 48) // Process record in the direct map, zero for native tasks
    Name (TSMB, 56) // Registered for MEMBARRIER_CMD_PRIVATE_EXPEDITED
    Name (TSFD, 552) // Process descriptor table (FDTS bytes), zero in threads
    Name (TSSS, 560) // Initial user stack pointer, startstack in /proc/<pid>/stat
    Name (TSCL, 712) // Closed or redirected implicit console descriptors
    Name (TSPH, 736) // User virtual address of the ELF program header table
    Name (TSPN, 744) // Number of ELF program headers
    Name (TSMA, 752) // Blocked signal bits
    Name (TSPE, 760) // Pending signal bits
    Name (TSEN, 768) // AT_ENTRY: the program entry point after relocation
    Name (TSIB, 776) // AT_BASE: load base of the ELF interpreter, or zero
    Name (TSTE, 784) // Last user fault: vector, error code and CR2 for the ucontext
    Name (TSAS, 808) // sigaltstack base, size and SS_AUTODISARM
    Name (TSOR, 832) // Syscall number + 1 of a restartable call a signal interrupted
    Name (TSKG, 944) // Shared kernel PML4 generation in this task's private root
    Name (TSSG, 952) // Backed pages in the sparse userspace stack
    Name (TSDW, 920) // On DKWH: write barrier to wait for, or zero to restart
    Name (TSPD, 928) // On PLHD: wake signature of the objects its last scan read, see SKCG
    Name (TSSD, 936) // On SKWH: wake signature of the descriptor it is blocked on
    Name (TSVP, 960) // Parent task suspended by vfork
    Name (TSGL, 968) // Thread group leader, zero in the leader itself
    Name (TSTN, 976) // Next thread in the group, starting at the leader
    Name (TSTD, 984) // Thread ID, zero when it equals the process ID
    Name (TSCT, 992) // clear_child_tid address
    Name (TSFK, 1000) // Futex key (direct-map address) while waiting
    Name (TSKX, 1008) // Exit at the next dispatch without ending the group
    Name (TSGX, 1016) // Leader: TGLX, TGSX and the group exit status
    Name (TSAC, 1024) // 64 Linux x86-64 sigaction records
    Name (TSSI, 3072) // 64 pending siginfo records of 16 bytes: code | (word at +24 << 32), word at +16
    Name (TSSX, 0x2000) // rt_sigreturn checks user extended CPU state here before loading it
    Name (SGFB, Buffer (440) {}) // Linux x86-64 rt_sigframe without its FP state
    Name (SGAB, Buffer (24) {}) // stack_t from userspace
    Name (SGAO, Buffer (24) {}) // stack_t returned to userspace
    // Linux sigcontext register order, as indexes into the saved register frame.
    Name (SGGR, Package () {7, 6, 5, 4, 3, 2, 1, 0, 8, 9, 10, 11, 12, 14, 13, 18, 15, 17})
    Name (SGSY, 0x400004D8) // SIGILL, SIGTRAP, SIGBUS, SIGFPE, SIGSEGV and SIGSYS
    Name (SGXS, Zero) // Bytes of user extended state in a signal frame
    Name (SGXM, Zero) // XCR0, or zero when FXSAVE is used
    Name (SGUM, 0x40100) // SIGKILL and SIGSTOP cannot be blocked
    Name (SGBF, Buffer (32) {})
    Name (WSTA, Buffer (4) {})
    CreateDWordField (WSTA, Zero, WVAL)
    Name (WRUS, Buffer (144) {}) // Zeroed Linux x86-64 struct rusage
    Name (FDLM, 1024)
    // Descriptor table: FDLM pointers to shared open file descriptions, then
    // FDLM close-on-exec bits.
    Name (FDTS, 8320)
    Name (UPTH, Buffer (1024) {})
    Name (DENT, Buffer (280) {}) // Largest aligned linux_dirent64 record
    Name (DOTS, Buffer (3) {0x2E, 0x2E, 0})
    Name (EXZR, Buffer (512) {})
    Name (USTA, Buffer (144) {}) // Linux x86-64 struct stat
    Name (UTSN, Buffer (390) {}) // Linux new_utsname, six 65-byte fields
    // Report Linux, which the kernel ABI is: installers and runtimes (glibc,
    // LWJGL, install scripts) check uname for "Linux" and a modern release.
    // The ASL identity is in /etc/os-release.
    Name (UTID, Package () {"Linux", "localhost", "6.12.0", "#1 SMP AMLAOT", "x86_64"})
    // The Linux x86-64 user top: 47-bit addresses less the last page, so a
    // syscall at the very top never returns to a non-canonical address.
    Name (USTP, 0x00007FFFFFFFF000)
    Name (USSZ, 0x400000) // 4 MiB of user stack address space
    Name (ELBS, 0x5555400000) // Load base of ET_DYN (PIE) executables, 2 MiB aligned
    Name (SYEV, 0x80)
    Name (UFEV, 0x81)
    Name (PFEV, 0x82)

    Method (SYIN, 0, NotSerialized)
    {
        XMSR (0xC0000081, (DSLE << 48) | (CSLE << 32)) // STAR
        XMSR (0xC0000082, SYEA)                    // LSTAR
        XMSR (0xC0000084, 0xFFFFFFFF)                 // FMASK
        XMSR (0xC0000080, XMSR (0xC0000080, Ones) | One)

        // Fill the identity once, leaving the padding and domain name zeroed.
        Local0 = Zero
        While (Local0 < SizeOf (UTID))
        {
            Local1 = DerefOf (Index (UTID, Local0))
            Local2 = Zero
            While (Local2 < SizeOf (Local1))
            {
                XSTB (XADR (UTSN) + Local0 * 65 + Local2, DerefOf (Index (Local1, Local2)))
                Increment (Local2)
            }
            Increment (Local0)
        }
    }

    // Refresh shared kernel entries while the kernel root is active.
    // The process never owns these entries or has ring-3 access to them.
    Method (UKRN, 2, NotSerialized)
    {
        If (XVWD (Arg0 + TSKG, Ones) == KPGE) { Return (Zero) }
        Local0 = HHDO + XCR3 () + 256 * 8
        Local1 = HHDO + Arg1 + 256 * 8
        Local2 = Local0 + 256 * 8
        While (Local0 < Local2)
        {
            XVWD (Local1, XVWD (Local0, Ones) & ~USER)
            Local0 += 8
            Local1 += 8
        }
        XSTQ (Arg0 + TSKG, KPGE)
        Return (Zero)
    }

    // Locate a user leaf even when PROT_NONE blocks access from ring 3.
    Method (UPTE, 2, NotSerialized)
    {
        Local0 = HHDO + XVWD (Arg0 + TSCR, Ones)
        Local1 = 39
        While (One)
        {
            Local2 = Local0 + (((Arg1 >> Local1) & 0x1FF) * 8)
            Local3 = XVWD (Local2, Ones)
            If (!(Local3 & PRES)) { Return (Zero) }
            If (Local1 == 12) { Return (Local2) }
            If (!(Local3 & USER) || (Local3 & LARG)) { Return (Zero) }
            Local0 = HHDO + (Local3 & PMSK)
            Local1 -= 9
        }
        Return (Zero)
    }

    // The stack has a fixed reservation and sparse backing in the task's root.
    // Return the new page's direct-map address.
    // USPG under the mm lock (see MMLK).
    Method (USPG, 2, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QSPG (Arg0, Arg1)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QSPG, 2, NotSerialized)
    {
        If (Arg1 < USTP - USSZ || Arg1 >= USTP) { Return (Zero) }
        Local0 = XVWD (Arg0 + TSCR, Ones)
        If (!Local0 || UPTE (Arg0, Arg1)) { Return (Zero) }
        Local1 = PALC ()
        If (!Local1) { Return (Zero) }
        Local2 = HHDO + Local1
        Local3 = PRES | USER | WRIT | VOWN
        If (XNXE ()) { Local3 |= NOEX }
        XCLR (Local2)
        If (!VPTE (HHDO + Local0, 39, Arg1, Local1 | Local3))
        {
            PDEL (Local1)
            Return (Zero)
        }
        XSTQ (Arg0 + TSSG, XVWD (Arg0 + TSSG, Ones) + One)
        Return (Local2)
    }

    // Translate a validated user address while staying in the kernel root.
    Method (UPHY, 3, NotSerialized)
    {
        Local0 = UPTE (Arg0, Arg1)
        If (!Local0)
        {
            // Kernel copies use the direct map, so they cannot fault in
            // stack or lazy pages. Back them here, then check permissions.
            If (!UFLT (Arg0, Arg1)) { Return (Zero) }
            Local0 = UPTE (Arg0, Arg1)
            If (!Local0) { Return (Zero) }
        }
        Local1 = XVWD (Local0, Ones)
        Local2 = USER | Arg2
        If ((Local1 & Local2) != Local2) { Return (Zero) }
        Return (HHDO + (Local1 & PMSK) + (Arg1 & (PGSZ - One)))
    }

    // A range record occupies one physical page: next link (+0), start (+8),
    // end (+16), leaf flags (+24), memfd open description (+32) and its file
    // offset (+40), a lazy marker (+48: 1 anonymous, 2 private file) and the
    // leaf protection for pages that a lazy range backs on first touch
    // (+56). URSZ bytes are in use, plus for a lazy file range its node,
    // with a reference (+160), and the file offset of its start (+168),
    // which follow the skip list links; USPL, UCUT and QCLN carry them over
    // and MFUM drops the reference.
    // The records form a skip list sorted by start: +0 is the level 0 link,
    // +64 the record's height and +64 + 8 * L the link at level L >= 1. The
    // first record is a sentinel with an empty range at zero and every
    // level, so lookups, gap checks and unmaps take O(log n) steps.
    Name (URSZ, 64)
    Name (USKL, 12) // Levels
    Name (USKS, 0x9E3779B97F4A7C15) // xorshift state for record heights
    Name (USKU, Buffer (12 * 8) {}) // Predecessor at each level, from USPR

    // The task's sentinel record, created with the list. Zero when no page is left.
    Method (USHD, 1, NotSerialized)
    {
        Local0 = TGRL (Arg0) + TSUL
        Local1 = XVWD (Local0, Ones)
        If (Local1) { Return (HHDO + Local1) }
        Local1 = PALC ()
        If (!Local1) { Return (Zero) }
        XCLR (HHDO + Local1)
        XSTQ (HHDO + Local1 + 64, USKL)
        XSTQ (Local0, Local1)
        Return (HHDO + Local1)
    }

    // Record the last record at each level whose start is below Arg1 in USKU
    // (the sentinel when there is none) and return the level 0 one, or zero
    // when the task has no list.
    Method (USPR, 2, NotSerialized)
    {
        Local0 = XVWD (TGRL (Arg0) + TSUL, Ones)
        If (!Local0) { Return (Zero) }
        Local0 += HHDO
        Local1 = USKL
        Local3 = XADR (USKU)
        While (Local1)
        {
            Decrement (Local1)
            Local5 = Zero
            If (Local1) { Local5 = 64 + Local1 * 8 }
            While (One)
            {
                Local2 = XVWD (Local0 + Local5, Ones)
                If (!Local2) { Break }
                If (XVWD (HHDO + Local2 + 8, Ones) >= Arg1) { Break }
                Local0 = HHDO + Local2
            }
            XSTQ (Local3 + Local1 * 8, Local0)
        }
        Return (Local0)
    }

    // Link the record at physical address Arg1 by its start. Zero when the
    // sentinel cannot be allocated.
    Method (USIN, 2, NotSerialized)
    {
        If (!USHD (Arg0)) { Return (Zero) }
        Local0 = HHDO + Arg1
        USPR (Arg0, XVWD (Local0 + 8, Ones))
        // Each level up holds a quarter of the records below it.
        Local2 = USKS
        Local2 ^= Local2 << 13
        Local2 ^= Local2 >> 7
        Local2 ^= Local2 << 17
        USKS = Local2
        Local1 = One
        While (Local1 < USKL)
        {
            If (Local2 & 3) { Break }
            Local2 >>= 2
            Increment (Local1)
        }
        XSTQ (Local0 + 64, Local1)
        Local3 = XADR (USKU)
        Local4 = Zero
        While (Local4 < Local1)
        {
            Local5 = Zero
            If (Local4) { Local5 = 64 + Local4 * 8 }
            Local6 = XVWD (Local3 + Local4 * 8, Ones)
            XSTQ (Local0 + Local5, XVWD (Local6 + Local5, Ones))
            XSTQ (Local6 + Local5, Arg1)
            Increment (Local4)
        }
        Return (One)
    }

    // Unlink the record at direct-map address Arg1; its start must be unchanged
    // relative to its neighbours.
    Method (USRM, 2, NotSerialized)
    {
        USPR (Arg0, XVWD (Arg1 + 8, Ones))
        Local0 = Arg1 - HHDO
        Local1 = XVWD (Arg1 + 64, Ones)
        Local3 = XADR (USKU)
        Local4 = Zero
        While (Local4 < Local1)
        {
            Local5 = Zero
            If (Local4) { Local5 = 64 + Local4 * 8 }
            Local6 = XVWD (Local3 + Local4 * 8, Ones)
            If (XVWD (Local6 + Local5, Ones) == Local0)
            {
                XSTQ (Local6 + Local5, XVWD (Arg1 + Local5, Ones))
            }
            Increment (Local4)
        }
    }

    // Direct-map address of the record that starts at Arg1, or zero.
    Method (USAT, 2, NotSerialized)
    {
        Local0 = USPR (Arg0, Arg1)
        If (!Local0) { Return (Zero) }
        Local1 = XVWD (Local0, Ones)
        If (!Local1) { Return (Zero) }
        Local1 += HHDO
        If (XVWD (Local1 + 8, Ones) != Arg1) { Return (Zero) }
        Return (Local1)
    }

    // Leaf protection bits for PROT_* flags.
    Method (UPFL, 1, NotSerialized)
    {
        Local0 = Zero
        If (Arg0) { Local0 = USER | (Arg0 & WRIT) }
        If (XNXE () && !(Arg0 & 4)) { Local0 |= NOEX }
        Return (Local0)
    }

    // Address of the first user leaf in [Arg1, Arg2) with any bit of Arg3 set,
    // or Arg2. Absent tables are skipped whole, so sparse ranges are cheap.
    Method (UNXW, 4, NotSerialized)
    {
        While (Arg1 < Arg2)
        {
            Local0 = HHDO + XVWD (Arg0 + TSCR, Ones)
            Local1 = 39
            Local2 = One
            While (Local2)
            {
                Local3 = XVWD (Local0 + (((Arg1 >> Local1) & 0x1FF) * 8), Ones)
                If (Local1 == 12)
                {
                    If (Local3 & Arg3) { Return (Arg1) }
                    Arg1 = (Arg1 | (PGSZ - One)) + One
                    Local2 = Zero
                }
                ElseIf (!(Local3 & PRES) || !(Local3 & USER) || (Local3 & LARG))
                {
                    Arg1 = (Arg1 | ((One << Local1) - One)) + One
                    Local2 = Zero
                }
                Else
                {
                    Local0 = HHDO + (Local3 & PMSK)
                    Local1 -= 9
                }
            }
        }
        Return (Arg2)
    }

    // Address of the first present user leaf in [Arg1, Arg2), or Arg2.
    Method (UNXT, 3, NotSerialized) { Return (UNXW (Arg0, Arg1, Arg2, PRES)) }

    // Direct-map address of the range record containing Arg1, or zero.
    Method (UREC, 2, NotSerialized)
    {
        Local0 = USPR (Arg0, Arg1 + One)
        If (!Local0) { Return (Zero) }
        If (XVWD (Local0 + 16, Ones) > Arg1) { Return (Local0) }
        Return (Zero)
    }

    // Split the range containing Arg1 so that a record starts at Arg1.
    // The new record takes the tail and any memfd reference of the original.
    Method (USPL, 2, NotSerialized)
    {
        Local0 = UREC (Arg0, Arg1)
        If (!Local0) { Return (Zero) }
        Local3 = XVWD (Local0 + 8, Ones)
        If (Local3 == Arg1) { Return (Zero) }
        Local1 = PALC ()
        If (!Local1) { Return (Zero - 12) } // ENOMEM
        Local1 += HHDO
        XMOV (Local1, Local0, URSZ)
        XSTQ (Local1 + 8, Arg1)
        If (XVWD (Local0 + 48, Ones) == 2)
        {
            XSTQ (Local1 + 160, XVWD (Local0 + 160, Ones))
            XSTQ (Local1 + 168, XVWD (Local0 + 168, Ones) + Arg1 - Local3)
            VREF (XVWD (Local0 + 160, Ones))
        }
        Local2 = XVWD (Local0 + 32, Ones)
        If (Local2)
        {
            XSTQ (Local1 + 40, XVWD (Local0 + 40, Ones) + Arg1 - Local3)
            XSTQ (Local2 + 16, XVWD (Local2 + 16, Ones) + One)
            XSTQ (Local2 + MFMC, XVWD (Local2 + MFMC, Ones) + One)
        }
        XSTQ (Local0 + 16, Arg1)
        USIN (Arg0, Local1 - HHDO) // The list exists, so this cannot fail.
        Return (Zero)
    }

    // Link an unpopulated anonymous range whose pages get the leaf
    // protection Arg3 on first touch. Returns the start or a negative errno.
    Method (ULZM, 4, NotSerialized)
    {
        Local0 = PALC ()
        If (!Local0) { Return (Zero - 12) }
        Local1 = HHDO + Local0
        Local2 = UANO
        If (XNXE ()) { Local2 |= NOEX }
        XSTQ (Local1 + 8, Arg1)
        XSTQ (Local1 + 16, Arg1 + Arg2)
        XSTQ (Local1 + 24, Local2)
        XSTQ (Local1 + 32, Zero)
        XSTQ (Local1 + 40, Zero)
        XSTQ (Local1 + 48, One)
        XSTQ (Local1 + 56, Arg3)
        If (!USIN (Arg0, Local0))
        {
            PDEL (Local0)
            Return (Zero - 12)
        }
        Return (Arg1)
    }

    // Back a stack page or a page of a lazy range on first touch. Returns the
    // page's direct-map address, or zero when the access must fault. Only
    // non-present faults arrive here, so a present page means another thread
    // backed it first and the access should simply be retried.
    // The mm lock (subsystem lock ID 0) guards user page tables and range
    // records against the unlocked fault path (UFFT). Every method that
    // changes them for an address space other threads may be running in
    // takes it through a wrapper: UFLT, USPG, SYMM, UPRT, SYMU, SYMA, SYMR,
    // UCLN and MFMP (their callers UMMP, UCUT, UDEL, ULZM, USIN, USRM, USPL,
    // UCLR and UTRC run inside one of them). Not wrapped, because no other
    // thread can run in that address space: exec loading into a fresh root
    // (ELLD, UMAP from ELSG, VDMP), teardown of a group's last member (SDEL)
    // and vfork's hand-back (UMOV). Readers under the scheduler lock need
    // nothing: UFFT only adds entries. XSBN nests, so UFLT reached from a
    // wrapped syscall through UPHY does not take it twice. Never hold it
    // across XSUL. Lock order: scheduler, then mm.
    Name (MMLK, Zero)

    // Back a page of a lazy anonymous range without the scheduler lock.
    // SSTP calls this after a user page fault, inside XUEN/XULV and holding
    // the mm lock. It writes no shared name: the record lookup repeats USPR
    // read-only (USPR stores into USKU), and pages come from XZPG. One when
    // the access can be retried; Zero sends the fault to UFLT under the
    // scheduler lock (stack pages, no lazy range, PROT_NONE, exhaustion).
    Method (UFFT, 2, NotSerialized)
    {
        If (Arg1 >= USTP - USSZ) { Return (Zero) } // stack reservation (USPG)
        If (UPTE (Arg0, Arg1)) { Return (One) } // another thread backed it
        Local0 = XVWD (TGRL (Arg0) + TSUL, Ones)
        If (!Local0) { Return (Zero) }
        Local0 += HHDO
        // The last record starting at or below Arg1 (as UREC).
        Local1 = USKL
        While (Local1)
        {
            Decrement (Local1)
            Local5 = Zero
            If (Local1) { Local5 = 64 + Local1 * 8 }
            While (One)
            {
                Local2 = XVWD (Local0 + Local5, Ones)
                If (!Local2) { Break }
                If (XVWD (HHDO + Local2 + 8, Ones) > Arg1) { Break }
                Local0 = HHDO + Local2
            }
        }
        If (XVWD (Local0 + 16, Ones) <= Arg1) { Return (Zero) }
        If (XVWD (Local0 + 48, Ones) != One) { Return (Zero) } // file ranges read the disk
        Local1 = XVWD (Local0 + 56, Ones)
        If (!(Local1 & USER)) { Return (Zero) } // PROT_NONE
        Arg1 &= ~(PGSZ - One)
        Local2 = XZPG ()
        If (!Local2) { Return (Zero) }
        If (!VPTE (HHDO + XVWD (Arg0 + TSCR, Ones), 39, Arg1,
            Local2 | Local1 | PRES | VOWN | UANO))
        {
            PDEL (Local2)
            Return (Zero)
        }
        UFAR (Arg0, Arg1, Local0, Local1 | PRES | VOWN | UANO)
        Return (One)
    }

    // Direct-map address of the 8 bytes at user address Arg1 of task Arg0,
    // when they lie in one present leaf that allows user access Arg2 (Zero
    // to read, WRIT to write); otherwise zero. For code without the
    // scheduler lock, which must hold the mm lock while it uses the result
    // (a sibling's munmap could free the frame). Never faults pages in, and
    // writes no shared name (UPHY can reach UFLT and USPR).
    Method (UQAD, 3, NotSerialized)
    {
        If (Arg1 >= USTP - 8 || (Arg1 & (PGSZ - One)) > PGSZ - 8) { Return (Zero) }
        Local0 = UPTE (Arg0, Arg1)
        If (!Local0) { Return (Zero) }
        Local0 = XVWD (Local0, Ones)
        Local1 = USER | Arg2
        If ((Local0 & Local1) != Local1) { Return (Zero) }
        Return (HHDO + (Local0 & PMSK) + (Arg1 & (PGSZ - One)))
    }

    // rt_sigprocmask for SYUL, with the same arguments as SGMS. Returns One
    // when done; Zero leaves everything unchanged for the locked SGMS (any
    // error, an absent page, or a pending signal the new mask unblocks,
    // which must be delivered before the call returns).
    Method (SYUM, 5, NotSerialized)
    {
        If (Arg4 != 8 || (Arg2 && Arg1 > 2)) { Return (Zero) }
        Local1 = XVWD (Arg0 + TSMA, Ones)
        Local2 = Local1
        XSBL (MMLK)
        If (Arg2)
        {
            Local0 = UQAD (Arg0, Arg2, Zero)
            If (!Local0)
            {
                XSBU (MMLK)
                Return (Zero)
            }
            Local2 = XVWD (Local0, Ones)
            If (!Arg1) { Local2 |= Local1 }
            ElseIf (Arg1 == One) { Local2 = Local1 & ~Local2 }
            Local2 &= ~SGUM
            If (XVWD (Arg0 + TSPE, Ones) & ~Local2)
            {
                XSBU (MMLK)
                Return (Zero)
            }
        }
        If (Arg3)
        {
            Local0 = UQAD (Arg0, Arg3, WRIT)
            If (!Local0)
            {
                XSBU (MMLK)
                Return (Zero)
            }
            XSTQ (Local0, Local1)
        }
        XSBU (MMLK)
        If (Arg2) { XSTQ (Arg0 + TSMA, Local2) }
        Return (One)
    }

    // Syscalls that SSTP completes without the scheduler lock (SMP_SCALING.md
    // step 7), inside XUEN/XULV. They touch only the calling task: getpid,
    // gettid, the uid and gid getters, sched_yield while nothing else is
    // runnable, and rt_sigprocmask. Returns One with RAX set, or Zero to run
    // the syscall under the lock (every error goes there too, so NSYC still
    // logs it; nothing is changed before Zero). Not here: getppid (the
    // parent's record can be reaped), clock_gettime (MNOW updates TMNS;
    // realtime and monotonic are in the vDSO anyway), and anything using a
    // shared staging buffer (SGBF, TMVL, GCBF).
    Method (SYUL, 1, NotSerialized)
    {
        Return (Zero) // BISECT
        Local0 = XVWD (Arg0 + TSFR, Ones)
        Local1 = XVWD (Local0 + 14 * 8, Ones) // RAX
        Local2 = XVWD (Local0 + 8 * 8, Ones)  // RDI
        If (Local1 == 39 || Local1 == 186) // getpid, gettid
        {
            Local3 = XVWD (XVWD (Arg0 + TSPR, Ones) + PRID, Ones)
            If (Local1 == 186 && XVWD (Arg0 + TSTD, Ones)) { Local3 = XVWD (Arg0 + TSTD, Ones) }
        }
        ElseIf (Local1 == 102 || Local1 == 104 || Local1 == 107 || Local1 == 108)
        {
            Local3 = UEID (Arg0)
        }
        ElseIf (Local1 == 24) // sched_yield: nothing else to run, so keep running
        {
            If (SQHD) { Return (Zero) }
            Local3 = Zero
        }
        ElseIf (Local1 == 14) // rt_sigprocmask
        {
            If (!SYUM (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones), XVWD (Local0 + 5 * 8, Ones))) { Return (Zero) }
            Local3 = Zero
        }
        Else { Return (Zero) }
        XSTQ (Local0 + 14 * 8, Local3)
        Return (One)
    }

    // UFLT under the mm lock (see MMLK).
    Method (UFLT, 2, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QFLT (Arg0, Arg1)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QFLT, 2, NotSerialized)
    {
        Local0 = UPTE (Arg0, Arg1)
        If (Local0) { Return (HHDO + (XVWD (Local0, Ones) & PMSK)) }
        Local0 = USPG (Arg0, Arg1)
        If (Local0) { Return (Local0) }
        Local0 = UREC (Arg0, Arg1)
        If (!Local0) { Return (Zero) }
        If (!XVWD (Local0 + 48, Ones)) { Return (Zero) }
        Local1 = XVWD (Local0 + 56, Ones)
        If (!(Local1 & USER)) { Return (Zero) } // PROT_NONE
        If (XVWD (Local0 + 48, Ones) == 2) { Return (QFLF (Arg0, Arg1, Local0, Local1)) }
        Arg1 &= ~(PGSZ - One)
        Local2 = XZPG ()
        If (!Local2) { Return (Zero) }
        If (!VPTE (HHDO + XVWD (Arg0 + TSCR, Ones), 39, Arg1,
            Local2 | Local1 | PRES | VOWN | UANO))
        {
            PDEL (Local2)
            Return (Zero)
        }
        UFAR (Arg0, Arg1, Local0, Local1 | PRES | VOWN | UANO)
        Return (HHDO + Local2)
    }

    // Fault around: back the untouched pages of lazy range Arg2 in the
    // aligned UFAS block around Arg1 with leaf flags Arg3, as Linux does for
    // anonymous memory with multi-size THP. A first touch then takes one
    // fault per block instead of one per page. Only empty leaves are filled;
    // the tables exist because the faulting page was just mapped.
    // Lazy private file ranges (ULZF): a fault copies the pages of an
    // aligned UFFW window around the faulting page from the page cache, so
    // mmap never reads the file. The window is made resident first (VENS).
    // In a fault from user mode (UFCX, set by SSTP) the reads are queued
    // and UFPK asks SSTP to park the task until they complete; the access
    // then simply faults again. Inside a syscall (UPHY) the syscall's own
    // mode applies: a restartable one restarts after the read, any other
    // reads synchronously. Bytes past the end of the file read as zero.
    Name (UFFW, 0x10000)
    Name (UFCX, Zero)
    Name (UFPK, Zero)
    Name (UFFV, Zero) // The faulting page's frame, while QFLF fills the window

    // Link a lazy private mapping of node Arg4 from file offset Arg5, with
    // leaf protection Arg3. Returns the start or a negative errno.
    Method (ULZF, 6, NotSerialized)
    {
        Local0 = ULZM (Arg0, Arg1, Arg2, Arg3)
        If (Local0 != Arg1) { Return (Local0) }
        Local1 = UREC (Arg0, Arg1)
        XSTQ (Local1 + 48, 2)
        XSTQ (Local1 + 160, Arg4)
        XSTQ (Local1 + 168, Arg5)
        VREF (Arg4)
        SPNM ("ULZF TEMP pid=0x", XVWD (XVWD (Arg0 + TSPR, Ones) + PRID, Ones))
        SPNM (" start=0x", Arg1)
        SPNM (" len=0x", Arg2)
        SPNM (" off=0x", Arg5)
        SPNM (" prot=0x", Arg3)
        SPNM (" size=0x", XVWD (Arg4 + VNSZ, Ones))
        SPUT (0x0D)
        SPUT (0x0A)
        Return (Arg1)
    }

    // QFLT for lazy file range Arg2 (protection Arg3) at user address Arg1.
    Method (QFLF, 4, NotSerialized)
    {
        Arg1 &= ~(PGSZ - One)
        Local0 = XVWD (Arg2 + 160, Ones) // Node
        Local1 = Arg1 & ~(UFFW - One)    // Window start
        If (Local1 < XVWD (Arg2 + 8, Ones)) { Local1 = XVWD (Arg2 + 8, Ones) }
        Local2 = (Arg1 & ~(UFFW - One)) + UFFW // Window end
        If (Local2 > XVWD (Arg2 + 16, Ones)) { Local2 = XVWD (Arg2 + 16, Ones) }
        Local3 = XVWD (Arg2 + 168, Ones) - XVWD (Arg2 + 8, Ones) // File offset minus address
        Local4 = XVWD (Local0 + VNSZ, Ones)
        // Make the window's bytes inside the file resident.
        Local5 = Local1 + Local3
        Local6 = Local2 + Local3
        If (Local6 > Local4) { Local6 = Local4 }
        If (Local5 < Local6)
        {
            Local7 = DKAS
            If (UFCX)
            {
                DKAS = One
                DKPD = Zero
            }
            Local5 = VENS (Local0, Local5, Local6 - Local5, Zero)
            If (UFCX)
            {
                DKAS = Local7
                If (DKPD)
                {
                    DKPD = Zero
                    UFPK = One
                    Return (Zero)
                }
            }
            If (Local5) { Return (Zero) }
        }
        // Copy every absent page of the window; the faulting page must work.
        UFFV = Zero
        Local5 = Local1
        While (Local5 < Local2)
        {
            If (!UPTE (Arg0, Local5))
            {
                Local6 = XZPG ()
                If (!Local6) { Break }
                Local7 = Local5 + Local3 // File offset of this page
                If (Local7 < Local4)
                {
                    Local1 = VCPA (Local0, Local7 / PGSZ)
                    If (!Local1)
                    {
                        PDEL (Local6)
                        Break
                    }
                    Local7 = Local4 - Local7
                    If (Local7 > PGSZ) { Local7 = PGSZ }
                    XMOV (HHDO + Local6, Local1, Local7)
                }
                If (!VPTE (HHDO + XVWD (Arg0 + TSCR, Ones), 39, Local5,
                    Local6 | Arg3 | PRES | VOWN | UANO))
                {
                    PDEL (Local6)
                    Break
                }
                If (Local5 == Arg1) { UFFV = Local6 }
            }
            Local5 += PGSZ
        }
        If (!UFFV) { Return (Zero) }
        Return (HHDO + UFFV)
    }

    Name (UFAS, 0x10000)
    Method (UFAR, 4, NotSerialized)
    {
        // The faulting page's leaf locates its table. Not ULTB: UFFT runs
        // this unlocked, and ULTB writes the shared name ULSK.
        Local0 = UPTE (Arg0, Arg1)
        If (!Local0) { Return (Zero) }
        Local0 &= ~(PGSZ - One)
        Local1 = Arg1 & ~(UFAS - One)
        Local2 = Local1 + UFAS
        Local3 = XVWD (Arg2 + 8, Ones)
        Local4 = XVWD (Arg2 + 16, Ones)
        If (Local1 < Local3) { Local1 = Local3 }
        If (Local2 > Local4) { Local2 = Local4 }
        While (Local1 < Local2)
        {
            Local5 = Local0 + (((Local1 >> 12) & 0x1FF) * 8)
            If (!XVWD (Local5, Ones))
            {
                Local6 = XZPG ()
                If (!Local6) { Return (Zero) }
                XSTQ (Local5, Local6 | Arg3)
            }
            Local1 += PGSZ
        }
        Return (Zero)
    }

    Method (UMAP, 7, NotSerialized)
    {
        Local0 = PALC ()
        If (!Local0) { Return (Zero) }
        Local1 = HHDO + Local0
        Local2 = Arg1 & ~(PGSZ - One)
        Local3 = (Arg1 + Arg2 + PGSZ - One) & ~(PGSZ - One)
        XVWD (Local1 + 8, Local2)
        XVWD (Local1 + 16, Local2)
        XVWD (Local1 + 24, Arg3)
        XVWD (Local1 + 32, Zero)
        XSTQ (Local1 + 48, Zero)
        XSTQ (Local1 + 56, Zero)
        If (!USIN (Arg0, Local0))
        {
            PDEL (Local0)
            Return (Zero)
        }

        While (Local2 < Local3)
        {
            Local4 = PALC ()
            If (!Local4) { Return (Zero) }
            Local5 = HHDO + Local4
            XCLR (Local5)
            Local6 = Local2
            If (Local6 < Arg1) { Local6 = Arg1 }
            If (Local6 < Arg1 + Arg5)
            {
                Local7 = Local2 + PGSZ
                If (Local7 > Arg1 + Arg5) { Local7 = Arg1 + Arg5 }
                If (Arg6)
                {
                    XMOV (Local5 + Local6 - Local2, Arg6 + Arg4 + Local6 - Arg1,
                        Local7 - Local6)
                }
                ElseIf (!XCPY (Local5 + Local6 - Local2, Arg4 + Local6 - Arg1,
                    Local7 - Local6))
                {
                    PDEL (Local4)
                    Return (Zero)
                }
            }
            If (!VPTE (HHDO + XVWD (Arg0 + TSCR, Ones), 39, Local2,
                Local4 | Arg3 | USER | PRES | VOWN))
            {
                PDEL (Local4)
                Return (Zero)
            }
            Local2 += PGSZ
            XVWD (Local1 + 16, Local2)
        }
        Return (One)
    }

    // Remove the user range record at direct-map address Arg1.
    Method (UDEL, 2, NotSerialized)
    {
        Local1 = Arg1
        Local0 = Local1 - HHDO
        Local2 = XVWD (Local1 + 8, Ones)
        Local3 = XVWD (Local1 + 16, Ones)
        Local4 = HHDO + XVWD (Arg0 + TSCR, Ones)
        While (Local2 < Local3)
        {
            VRMV (Local4, 39, Local2, !XVWD (Local1 + 32, Ones))
            Local2 += PGSZ
        }
        USRM (Arg0, Local1)
        MFUM (Local1)
        PDEL (Local0)
    }

    // The private root is inactive during teardown. Visit each owned table
    // once, including sparse stack pages and PROT_NONE leaves.
    Method (UFTB, 3, NotSerialized)
    {
        Local0 = HHDO + Arg0
        Local1 = Local0 + Arg2 * 8
        While (Local0 < Local1)
        {
            Local2 = XVWD (Local0, Ones)
            If ((Local2 & (PRES | VOWN)) == (PRES | VOWN))
            {
                If (Arg1) { UFTB (Local2 & PMSK, Arg1 - One, 512) }
                Else { PDEL (Local2 & PMSK) }
            }
            Local0 += 8
        }
        PDEL (Arg0)
        Return (Zero)
    }

    Method (SDEL, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSCR, Ones)
        Local1 = XVWD (Arg0 + TSFD, Ones)
        If (Local1 && !XVWD (Arg0 + TSGL, Ones))
        {
            Local2 = Local1
            While (Local2 < Local1 + FDLM * 8)
            {
                FDCL (Local2)
                Local2 += 8
            }
            XSTQ (Arg0 + TSFD, Zero)
            VUNM (Local1, FDTS)
        }
        VREL (VCWD (Arg0))
        Local1 = XVWD (TGRL (Arg0) + TSUL, Ones)
        While (Local1)
        {
            Local2 = XVWD (HHDO + Local1, Ones)
            MFUM (HHDO + Local1)
            PDEL (Local1)
            Local1 = Local2
        }
        // Upper-half kernel mappings are shared with the active kernel root.
        If (Local0) { UFTB (Local0, 3, 256) }
        Return (VUNM (Arg0, TSIZ))
    }

    // Read an ELF field from the boot module or an already bounded archive image.
    Method (ELWD, 3, NotSerialized)
    {
        If (!Arg0) { Return (XIMG (Arg1, Arg2)) }
        Local0 = Zero
        Local1 = Zero
        While (Local1 < Arg2)
        {
            Local0 |= XBYT (Arg0 + Arg1 + Local1) << (Local1 * 8)
            Increment (Local1)
        }
        Return (Local0)
    }

    // Validate and load one PT_LOAD header at load base Arg5. Return 2 if it
    // covers the (relocated) entry point.
    Method (ELSG, 6, NotSerialized)
    {
        Local0 = ELWD (Arg4, Arg1 + 4, 4)  // p_flags
        Local1 = ELWD (Arg4, Arg1 + 8, 8)  // p_offset
        Local2 = ELWD (Arg4, Arg1 + 16, 8) // p_vaddr
        If (Local2 >= USTP) { Return (Zero) }
        Local2 += Arg5
        Local3 = ELWD (Arg4, Arg1 + 32, 8) // p_filesz
        Local4 = ELWD (Arg4, Arg1 + 40, 8) // p_memsz
        Local5 = ELWD (Arg4, Arg1 + 48, 8) // p_align
        Local6 = USTP - USSZ - PGSZ
        If ((Local0 & ~7) || !(Local0 & 4) || (Local0 & 3) == 3 ||
            Local1 > Arg2 || Local3 > Arg2 - Local1 || Local3 > Local4 ||
            Local2 < UMMA || Local2 >= Local6 || Local4 > Local6 - Local2 ||
            ((Local2 ^ Local1) & (PGSZ - One)))
        {
            Return (Zero)
        }
        If (Local5 > One && ((Local5 & (Local5 - One)) ||
            ((Local2 ^ Local1) & (Local5 - One)))) { Return (Zero) }
        If (!Local4) { Return (One) }

        // Segments are private copies, so mprotect may change them (RELRO).
        Local7 = UANO
        If (Local0 & 2) { Local7 |= WRIT }
        If (!(Local0 & One) && XNXE ()) { Local7 |= NOEX }
        If (!UMAP (Arg0, Local2, Local4, Local7, Local1, Local3, Arg4)) { Return (Zero) }
        If ((Local0 & One) && Arg3 >= Local2 && Arg3 - Local2 < Local3)
        {
            Return (2)
        }
        Return (One)
    }

    // Publish the program header table only when a load segment maps it in full.
    Method (ELPH, 4, NotSerialized)
    {
        If (XVWD (Arg0 + TSPH, Ones)) { Return (Zero) }
        Local0 = ELWD (Arg2, 32, 8)
        Local1 = ELWD (Arg2, 56, 2)
        Local2 = ELWD (Arg2, Arg1 + 8, 8) // p_offset
        Local3 = ELWD (Arg2, Arg1 + 32, 8) // p_filesz
        If (Local0 < Local2) { Return (Zero) }
        Local0 -= Local2
        If (Local0 > Local3 || Local1 * 56 > Local3 - Local0) { Return (Zero) }
        XSTQ (Arg0 + TSPH, ELWD (Arg2, Arg1 + 16, 8) + Local0 + Arg3)
        XSTQ (Arg0 + TSPN, Local1)
        Return (Zero)
    }

    Name (ELIB, 0x7FC0000000) // Load base of the ELF interpreter (ld.so)
    Name (ELIP, Buffer (256) {}) // PT_INTERP path of the program being loaded
    Name (ELIL, Zero) // Its length without the terminator, zero for none
    Name (ELER, Zero) // Errno for a failed ELLD, zero for ENOEXEC

    // Copy the PT_INTERP path at program header Arg1 of the image at Arg0
    // (Arg2 bytes long) into ELIP. Return zero if it is malformed.
    Method (ELIC, 3, NotSerialized)
    {
        Local0 = ELWD (Arg0, Arg1 + 8, 8)  // p_offset
        Local1 = ELWD (Arg0, Arg1 + 32, 8) // p_filesz
        If (ELIL || Local1 < 2 || Local1 > SizeOf (ELIP) ||
            Local0 > Arg2 || Local1 > Arg2 - Local0) { Return (Zero) }
        Local2 = Zero
        While (Local2 < Local1)
        {
            XSTB (XADR (ELIP) + Local2, ELWD (Arg0, Local0 + Local2, One))
            Increment (Local2)
        }
        If (XBYT (XADR (ELIP) + Local1 - One)) { Return (Zero) }
        ELIL = Local1 - One
        Return (One)
    }

    // Load the program Arg1 (a vnode, or zero for the boot module) and, when
    // it names one in PT_INTERP, its interpreter. Return the address to start
    // at: the interpreter's entry point, or the program's.
    Method (ELLD, 2, NotSerialized)
    {
        ELIL = Zero
        ELER = Zero
        Local0 = ELIM (Arg0, Arg1, One)
        If (!Local0) { Return (Zero) }
        XSTQ (Arg0 + TSEN, Local0)
        XSTQ (Arg0 + TSIB, Zero)
        If (!ELIL)
        {
            VDMP (Arg0)
            Return (Local0)
        }
        Local1 = VWAL (VROT, XADR (ELIP), ELIL)
        If (Local1 >= Zero - 4095)
        {
            ELER = Local1 // Linux reports a missing interpreter as ENOENT.
            Return (Zero)
        }
        If (XVWD (Local1 + VNTY, Ones) == 4)
        {
            ELER = Zero - 21 // EISDIR
            Return (Zero)
        }
        If (!VFEX (Local1)) { Return (Zero) }
        Local0 = ELIM (Arg0, Local1, Zero)
        If (!Local0) { Return (Zero) }
        XSTQ (Arg0 + TSIB, ELIB)
        VDMP (Arg0)
        Return (Local0)
    }

    // Load one ELF image. Arg2 is one for the program and zero for its
    // interpreter, which must be ET_DYN, loads at ELIB and has no PT_INTERP.
    Method (ELIM, 3, NotSerialized)
    {
        Local6 = Zero
        If (Arg1)
        {
            Local0 = XVWD (Arg1 + VNSZ, Ones)
            If (VENS (Arg1, Zero, Local0, Zero)) { Return (Zero) }
            Local6 = XVWD (Arg1 + VNDA, Ones)
        }
        Else { Local0 = XIMG (Zero, Zero) }
        If (Local0 == Ones || Local0 < 64 ||
            (ELWD (Local6, Zero, 8) & 0x00FFFFFFFFFFFFFF) != 0x00010102464C457F ||
            (ELWD (Local6, 16, 4) | One) != 0x003E0003 || ELWD (Local6, 20, 4) != One ||
            ELWD (Local6, 52, 4) != 0x00380040)
        {
            Return (Zero)
        }
        // ET_EXEC loads at its link addresses, ET_DYN (PIE) at ELBS.
        Local7 = Zero
        If (ELWD (Local6, 16, 2) == 3)
        {
            Local7 = ELBS
            If (!Arg2) { Local7 = ELIB }
        }
        ElseIf (!Arg2) { Return (Zero) }
        Local1 = ELWD (Local6, 24, 8) // e_entry
        If (Local1 >= USTP) { Return (Zero) }
        Local1 += Local7
        Local2 = ELWD (Local6, 32, 8) // e_phoff
        Local3 = ELWD (Local6, 56, 2) // e_phnum
        If (Local2 < 64 || Local2 > Local0 || !Local3 ||
            Local3 == 0xFFFF || Local3 > (Local0 - Local2) / 56)
        {
            Return (Zero)
        }

        Local4 = Zero
        While (Local3)
        {
            Local5 = ELWD (Local6, Local2, 4)
            If (Local5 == One)
            {
                Local5 = ELSG (Arg0, Local2, Local0, Local1, Local6, Local7)
                If (!Local5) { Return (Zero) }
                If (Arg2) { ELPH (Arg0, Local2, Local6, Local7) }
                If (Local5 == 2) { Local4 = One }
            }
            ElseIf (Local5 == 3)
            {
                If (!Arg2) { Return (Zero) }
                If (!ELIC (Local6, Local2, Local0)) { Return (Zero) }
            }
            ElseIf (Local5 == 0x6474E551 && (ELWD (Local6, Local2 + 4, 4) & One))
            {
                Return (Zero)
            }
            Local2 += 56
            Decrement (Local3)
        }
        If (!Local4) { Return (Zero) }
        If (!Arg2) { Return (Local1) }
        If (!USPG (Arg0, USTP - PGSZ)) { Return (Zero) }
        Return (Local1)
    }

    // Validate ownership and required permissions before accessing user memory.
    Method (URNG, 4, NotSerialized)
    {
        If (!Arg2) { Return (One) }
        If (Arg1 < PGSZ || Arg1 >= USTP || Arg2 > USTP - Arg1) { Return (Zero) }
        Local0 = Arg1 & ~(PGSZ - One)
        Local1 = Arg1 + Arg2
        While (Local0 < Local1)
        {
            If (!UPHY (Arg0, Local0, Arg3)) { Return (Zero) }
            Local0 += PGSZ
        }
        Return (One)
    }

    // Copy to a validated user buffer using the physical direct map.
    Method (UCOP, 4, NotSerialized)
    {
        If (!URNG (Arg0, Arg1, Arg3, WRIT)) { Return (Zero) }
        While (Arg3)
        {
            Local0 = UPHY (Arg0, Arg1, WRIT)
            If (!Local0) { Return (Zero) }
            Local1 = PGSZ - (Arg1 & (PGSZ - One))
            If (Local1 > Arg3) { Local1 = Arg3 }
            XMOV (Local0, Arg2, Local1)
            Arg1 += Local1
            Arg2 += Local1
            Arg3 -= Local1
        }
        Return (One)
    }

    Name (RBUF, Buffer (8) {})
    Method (SYGR, 4, NotSerialized)
    {
        If (Arg3 & ~7) { Return (Zero - 22) }
        If (!Arg2) { Return (Zero) }
        If (!(XCPD (One, 2) & 0x40000000)) { Return (Zero - 38) }
        If (Arg2 > 0x7FFFF000) { Arg2 = 0x7FFFF000 }
        If (!URNG (Arg0, Arg1, Arg2, WRIT)) { Return (Zero - 14) }
        Local0 = XADR (RBUF)
        Local1 = Zero
        While (Local1 < Arg2)
        {
            If (!XRNG (Local0))
            {
                If (Local1) { Return (Local1) }
                Return (Zero - 11)
            }
            Local2 = Arg2 - Local1
            If (Local2 > 8) { Local2 = 8 }
            If (!UCOP (Arg0, Arg1 + Local1, Local0, Local2))
            {
                If (Local1) { Return (Local1) }
                Return (Zero - 14)
            }
            Local1 += Local2
        }
        Return (Local1)
    }

    // Copy a validated userspace buffer into kernel-owned storage.
    Method (UCPY, 4, NotSerialized)
    {
        If (!URNG (Arg0, Arg2, Arg3, Zero)) { Return (Zero) }
        While (Arg3)
        {
            Local0 = UPHY (Arg0, Arg2, Zero)
            If (!Local0) { Return (Zero) }
            Local1 = PGSZ - (Arg2 & (PGSZ - One))
            If (Local1 > Arg3) { Local1 = Arg3 }
            XMOV (Arg1, Local0, Local1)
            Arg1 += Local1
            Arg2 += Local1
            Arg3 -= Local1
        }
        Return (One)
    }

    // Copy the path from userspace and select the starting directory.
    Method (UENT, 3, NotSerialized)
    {
        Return (UPRS (Arg0, Arg1, Arg2, Zero))
    }

    Method (UPAR, 3, NotSerialized)
    {
        Return (UPRS (Arg0, Arg2, Arg1, One))
    }

    Method (UPRS, 4, NotSerialized)
    {
        If (!Arg1 || Arg1 >= USTP) { Return (Zero - 14) } // EFAULT
        Local0 = XADR (UPTH)
        Local1 = Zero
        While (Local1 < SizeOf (UPTH))
        {
            If (Arg1 + Local1 >= USTP) { Return (Zero - 14) }
            Local2 = UPHY (Arg0, Arg1 + Local1, Zero)
            If (!Local2) { Return (Zero - 14) }
            Local3 = XBYT (Local2)
            If (!Local3) { Break }
            XSTB (Local0 + Local1, Local3)
            Increment (Local1)
        }
        If (!Local1) { Return (Zero - 2) } // ENOENT
        If (Local1 == SizeOf (UPTH)) { Return (Zero - 36) } // ENAMETOOLONG
        Local2 = VROT
        // "/proc/self/fd/<n>/rest": fd n's file stands in for the link, as
        // on Linux (Claude Code creates directories under an O_PATH fd).
        // The bare link itself is handled by open and readlink.
        Local4 = PFDK (Arg0, Local0, Local1)
        If (Local4 != Ones && PFDL < Local1)
        {
            Local3 = UFDL (Arg0, Local4)
            If (!Local3) { Return (Zero - 2) }
            Local2 = XVWD (Local3, Ones)
            If (SKLK (Local2)) { Return (Zero - 20) }
            Local0 += PFDL
            Local1 -= PFDL
        }
        If (XBYT (Local0) != 0x2F)
        {
            If ((Arg2 & 0xFFFFFFFF) == 0xFFFFFF9C) { Local2 = VCWD (Arg0) }
            Else
            {
                Local3 = UFDL (Arg0, Arg2 & 0xFFFFFFFF)
                If (!Local3) { Return (Zero - 9) }
                Local2 = XVWD (Local3, Ones)
                If (SKLK (Local2)) { Return (Zero - 20) }
            }
        }
        If (XVWD (Local2 + VNTY, Ones) != 4) { Return (Zero - 20) }
        If (Arg3 & One) { Return (VPAR (Local2, Local0, Local1, Arg0)) }
        Return (VWAT (Local2, Local0, Local1, Arg0, Arg3))
    }

    Method (VWAL, 3, NotSerialized)
    {
        Return (VWAT (Arg0, Arg1, Arg2, Zero, Zero))
    }

    Method (VWAT, 5, NotSerialized)
    {
        Local0 = Arg0
        Local1 = Zero
        While (Local1 < Arg2)
        {
            If (XVWD (Local0 + VNTY, Ones) != 4) { Return (Zero - 20) }
            If (XBYT (Arg1 + Local1) == 0x2F)
            {
                Increment (Local1)
                Continue
            }
            Local2 = Local1
            While (Local1 < Arg2)
            {
                If (XBYT (Arg1 + Local1) == 0x2F) { Break }
                Increment (Local1)
            }
            Local3 = Local1 - Local2
            If (Local3 > 255) { Return (Zero - 36) }
            Local2 += Arg1
            // Path lookups run on every open and stat. Keep dot components
            // allocation-free so misses cannot exhaust the early AML arena.
            If (XBYT (Local2) == 0x2E)
            {
                If (Local3 == One) { Continue }
                If (Local3 == 2 && XBYT (Local2 + One) == 0x2E)
                {
                    Local4 = XVWD (Local0 + VNPA, Ones)
                    If (Local4) { Local0 = Local4 }
                    Continue
                }
            }
            Local0 = VFIN (Local0, Local2, Local3)
            If (!Local0) { Return (Zero - 2) }
            If (Local0 == PCSL && (Local1 < Arg2 || !(Arg4 & 2)))
            {
                If (!Arg3) { Return (Zero - 2) }
                Local0 = XVWD (XVWD (Arg3 + TSPR, Ones) + PRND, Ones)
                If (!Local0) { Return (Zero - 2) }
            }
            // /proc/<pid>/exe resolves to the executable itself.
            If (XVWD (Local0 + VNTY, Ones) == 10 && XVWD (Local0 + VNPR, Ones) == 14 &&
                (Local1 < Arg2 || !(Arg4 & 2)))
            {
                Local0 = XVWD (XVWD (Local0 + VNPD, Ones) + PRXV, Ones)
                If (!Local0) { Return (Zero - 2) }
            }
            If (Local0 != PCSL && XVWD (Local0 + VNTY, Ones) == 10)
            {
                If (!XVWD (Local0 + VNDA, Ones) && XVWD (Local0 + VNFO, Ones))
                {
                    If (!EXSL (Local0, XVWD (Local0 + VNFO, Ones))) { Return (Zero - 5) }
                }
                Local5 = Local1
                While (Local5 < Arg2 && XBYT (Arg1 + Local5) == 0x2F) { Increment (Local5) }
                If (Local5 < Arg2 || !(Arg4 & 2))
                {
                    If ((Arg4 >> 16) >= 40) { Return (Zero - 40) } // ELOOP
                    Local6 = XVWD (Local0 + VNSZ, Ones)
                    If (!Local6) { Return (Zero - 2) }
                    Local4 = XVWD (Local0 + VNPA, Ones)
                    If (XBYT (XVWD (Local0 + VNDA, Ones)) == 0x2F) { Local4 = VROT }
                    Local0 = VWAT (Local4, XVWD (Local0 + VNDA, Ones), Local6, Arg3,
                        ((Arg4 >> 16) + 1) << 16)
                    If (Local0 >= Zero - 4095) { Return (Local0) }
                }
            }
        }
        Return (Local0)
    }

    Method (FDCL, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0, Ones)
        If (!Local0) { Return (Zero - 9) }
        XSTQ (Arg0, Zero)
        Return (FREL (Local0))
    }

    Method (FREL, 1, NotSerialized)
    {
        Local0 = Arg0
        Local1 = XVWD (Local0 + 16, Ones) - One
        If (Local1) { XSTQ (Local0 + 16, Local1) }
        Else
        {
            If (XVWD (Local0, Ones) == XADR (SKND))
            {
                SKCL (Local0)
                Return (Zero)
            }
            If (XVWD (Local0, Ones) == XADR (INND))
            {
                INCL (Local0)
                Return (Zero)
            }
            If (XVWD (Local0, Ones) == XADR (MFND))
            {
                MFDL (Local0)
                Return (Zero)
            }
            If (XVWD (Local0, Ones) == XADR (EPND))
            {
                EPDL (Local0)
                Return (Zero)
            }
            If (XVWD (Local0, Ones) == XADR (EFND))
            {
                PDEL (Local0 - HHDO)
                Return (Zero)
            }
            If (Local0 == MSOP) { MSOP = Zero }
            If (Local0 == FBBZ) { FBBZ = Zero }
            If (Local0 == FBOW)
            {
                VBIX = 9
                VBDT = Zero
                FBOW = Zero
                FBPG = Zero
            }
            If (Local0 == KSOP)
            {
                KSOP = Zero
                KMOD &= 4
                KSKP = Zero
            }
            Local2 = XVWD (Local0, Ones)
            If (Local2)
            {
                // Generated text in a buffer of its own: maps and livepatch files.
                If ((XVWD (Local2 + VNPR, Ones) == 13 || LPKD (Local2)) && XVWD (Local0 + 48, Ones))
                {
                    VUNM (XVWD (Local0 + 32, Ones), XVWD (Local0 + 48, Ones))
                }
            }
            VREL (Local2)
            PDEL (Local0 - HHDO)
        }
        Return (Zero)
    }

    Method (UFDL, 2, NotSerialized)
    {
        If (Arg1 >= FDLM) { Return (Zero) }
        Local0 = XVWD (TGRL (Arg0) + TSFD, Ones)
        If (!Local0) { Return (Zero) }
        Return (XVWD (Local0 + Arg1 * 8, Ones))
    }

    // Allocate the descriptor table of a new process record.
    Method (FDTA, 1, NotSerialized)
    {
        Local0 = WRIT
        If (XNXE ()) { Local0 |= NOEX }
        Local1 = VALL (FDTS, Local0)
        XSTQ (Arg0 + TSFD, Local1)
        Return (Local1)
    }

    // Slot of descriptor Arg1 (below FDLM) in the process's table.
    Method (FDSA, 2, NotSerialized)
    {
        Return (XVWD (TGRL (Arg0) + TSFD, Ones) + Arg1 * 8)
    }

    // Word that holds descriptor Arg1's close-on-exec bit.
    Method (FDCA, 2, NotSerialized)
    {
        Return (XVWD (TGRL (Arg0) + TSFD, Ones) + FDLM * 8 + (Arg1 >> 6) * 8)
    }

    Method (FDGC, 2, NotSerialized)
    {
        Return ((XVWD (FDCA (Arg0, Arg1), Ones) >> (Arg1 & 63)) & One)
    }

    Method (FDSC, 3, NotSerialized)
    {
        Local0 = FDCA (Arg0, Arg1)
        Local1 = XVWD (Local0, Ones) & ~(One << (Arg1 & 63))
        If (Arg2) { Local1 |= One << (Arg1 & 63) }
        XSTQ (Local0, Local1)
    }

    Method (SSTD, 2, NotSerialized)
    {
        Return (Arg1 < 3 && !(XVWD (TGRL (Arg0) + TSCL, Ones) & (One << Arg1)) &&
            !UFDL (Arg0, Arg1))
    }

    Method (SYDP, 3, NotSerialized)
    {
        If (Arg1 >= FDLM || Arg2 >= FDLM) { Return (Zero - 9) }
        Local0 = UFDL (Arg0, Arg1)
        If (Arg1 == Arg2)
        {
            If (Local0 || SSTD (Arg0, Arg1)) { Return (Arg2) }
            Return (Zero - 9)
        }
        If (!Local0)
        {
            If (SSTD (Arg0, Arg1)) { Return (Zero - 38) }
            Return (Zero - 9)
        }

        XSTQ (Local0 + 16, XVWD (Local0 + 16, Ones) + One)
        Local1 = FDSA (Arg0, Arg2)
        FDCL (Local1)
        XSTQ (Local1, Local0)
        FDSC (Arg0, Arg2, Zero)
        If (Arg2 < 3) { XSTQ (TGRL (Arg0) + TSCL, XVWD (TGRL (Arg0) + TSCL, Ones) | (One << Arg2)) }
        Return (Arg2)
    }

    Method (SYFC, 4, NotSerialized)
    {
        Local0 = UFDL (Arg0, Arg1)
        If (!Local0)
        {
            If (SSTD (Arg0, Arg1))
            {
                // The implicit console: never close-on-exec, opened O_RDWR.
                If (Arg2 == One || Arg2 == 2) { Return (Zero) } // F_GETFD, F_SETFD
                If (Arg2 == 3) { Return (2) } // F_GETFL
                Return (Zero - 38)
            }
            Return (Zero - 9)
        }
        If (Arg2 == Zero || Arg2 == 1030) // F_DUPFD / F_DUPFD_CLOEXEC
        {
            If (Arg3 >= FDLM) { Return (Zero - 22) }
            While (Arg3 < FDLM)
            {
                If (!UFDL (Arg0, Arg3) && !SSTD (Arg0, Arg3))
                {
                    SYDP (Arg0, Arg1, Arg3)
                    If (Arg2 == 1030) { FDSC (Arg0, Arg3, One) }
                    Return (Arg3)
                }
                Increment (Arg3)
            }
            Return (Zero - 24)
        }
        If (Arg2 == One) { Return (FDGC (Arg0, Arg1)) } // F_GETFD
        If (Arg2 == 2) // F_SETFD
        {
            FDSC (Arg0, Arg1, Arg3 & One)
            Return (Zero)
        }
        Local3 = XVWD (Local0, Ones)
        If (SKLK (Local3)) { Return (SKFC (Local0, Arg2, Arg3)) }
        If (Local3 == XADR (EFND) || Local3 == XADR (EPND))
        {
            If (Arg2 == 3) { Return (XVWD (Local0 + 40, Ones)) } // F_GETFL
            If (Arg2 == 4) // F_SETFL
            {
                XSTQ (Local0 + 40, (XVWD (Local0 + 40, Ones) & 3) | (Arg3 & 0x800))
                Return (Zero)
            }
        }
        If (Arg2 >= 5 && Arg2 <= 7) { Return (RLSY (Arg0, Local0, Arg2, Arg3)) } // F_GETLK, F_SETLK, F_SETLKW
        If (Local3 == XADR (MFND))
        {
            If (Arg2 == 1034) { Return (XVWD (Local0 + MFSL, Ones)) } // F_GET_SEALS
            If (Arg2 == 1033) // F_ADD_SEALS
            {
                Local4 = XVWD (Local0 + MFSL, Ones)
                If (Local4 & One) { Return (Zero - One) }
                // SEAL, SHRINK, GROW and EXEC; WRITE is not enforced yet.
                If (Arg3 & ~0x27) { Return (Zero - 22) }
                XSTQ (Local0 + MFSL, Local4 | Arg3)
                Return (Zero)
            }
        }
        If (Arg2 == 3) { Return (XVWD (Local0 + 40, Ones)) } // F_GETFL
        If (Arg2 == 4 && XVWD (Local3 + VNMD, Ones)) // F_SETFL
        {
            XSTQ (Local0 + 40, (XVWD (Local0 + 40, Ones) & 3) | (Arg3 & 0x400))
            Return (Zero)
        }
        Return (Zero - 22)
    }

    Name (PFDB, Buffer (48) {})
    Name (PFDL, Zero) // Length of the prefix PFDK matched

    // Does the Arg2-byte kernel path at Arg1 start with "/proc/self/fd/<n>"
    // or "/proc/<task Arg0's pid>/fd/<n>", followed by "/" or its end?
    // Returns n and sets PFDL to the prefix length, or returns Ones.
    Method (PFDK, 3, NotSerialized)
    {
        // "/proc/"
        If (Arg2 < 15) { Return (Ones) }
        If (XBYT (Arg1) != 0x2F || XBYT (Arg1 + 1) != 0x70 || XBYT (Arg1 + 2) != 0x72 ||
            XBYT (Arg1 + 3) != 0x6F || XBYT (Arg1 + 4) != 0x63 || XBYT (Arg1 + 5) != 0x2F)
        {
            Return (Ones)
        }
        Local1 = 6
        If (XBYT (Arg1 + 6) == 0x73) // "self"
        {
            If (XBYT (Arg1 + 7) != 0x65 || XBYT (Arg1 + 8) != 0x6C || XBYT (Arg1 + 9) != 0x66)
            {
                Return (Ones)
            }
            Local1 = 10
        }
        Else
        {
            Local3 = Zero
            While (Local1 < Arg2 && XBYT (Arg1 + Local1) >= 0x30 && XBYT (Arg1 + Local1) <= 0x39)
            {
                Local3 = Local3 * 10 + XBYT (Arg1 + Local1) - 0x30
                Increment (Local1)
            }
            If (Local1 == 6 || Local3 != SKPD (Arg0)) { Return (Ones) }
        }
        // "/fd/"
        If (Local1 + 4 >= Arg2) { Return (Ones) }
        If (XBYT (Arg1 + Local1) != 0x2F || XBYT (Arg1 + Local1 + 1) != 0x66 ||
            XBYT (Arg1 + Local1 + 2) != 0x64 || XBYT (Arg1 + Local1 + 3) != 0x2F)
        {
            Return (Ones)
        }
        Local1 += 4
        Local2 = Local1
        Local3 = Zero
        While (Local1 < Arg2 && XBYT (Arg1 + Local1) >= 0x30 && XBYT (Arg1 + Local1) <= 0x39 &&
            Local3 < 0x10000)
        {
            Local3 = Local3 * 10 + XBYT (Arg1 + Local1) - 0x30
            Increment (Local1)
        }
        If (Local1 == Local2) { Return (Ones) }
        If (Local1 < Arg2)
        {
            If (XBYT (Arg1 + Local1) != 0x2F) { Return (Ones) }
        }
        PFDL = Local1
        Return (Local3)
    }

    // Is task Arg0's path Arg1 exactly "/proc/self/fd/<n>" or
    // "/proc/<own pid>/fd/<n>"? Returns n, or Ones.
    Method (PFDN, 2, NotSerialized)
    {
        Local0 = XADR (PFDB)
        Local1 = Zero
        While (Local1 < 47)
        {
            Local2 = UPHY (Arg0, Arg1 + Local1, Zero)
            If (!Local2) { Return (Ones) }
            Local2 = XBYT (Local2)
            XSTB (Local0 + Local1, Local2)
            If (!Local2) { Break }
            Increment (Local1)
        }
        If (Local1 == 47) { Return (Ones) }
        Local2 = PFDK (Arg0, Local0, Local1)
        If (Local2 == Ones || PFDL != Local1) { Return (Ones) }
        Return (Local2)
    }

    Method (SYOP, 5, NotSerialized)
    {
        // open("/proc/self/fd/<n>"): Linux opens the file anew; here the new
        // descriptor shares fd n's open description, so offset and access mode
        // are shared too (a read-only reopen of a memfd stays writable).
        // Firefox reopens its shared memory this way to make read-only copies.
        Local0 = PFDN (Arg0, Arg2)
        If (Local0 != Ones)
        {
            Local1 = UFDL (Arg0, Local0)
            If (!Local1) { Return (Zero - 2) }
            If (Arg3 & 0x40)
            {
                If (Arg3 & 0x80) { Return (Zero - 17) } // O_CREAT | O_EXCL: it exists
            }
            Local2 = FINS (Arg0, Local1, Arg3)
            If (Local2 < Zero - 4095) { XSTQ (Local1 + 16, XVWD (Local1 + 16, Ones) + One) }
            Return (Local2)
        }
        Local0 = UPRS (Arg0, Arg2, Arg1, (Arg3 >> 16) & 2)
        If (Local0 == PCSL) { Return (Zero - 40) }
        If ((Arg3 & 0x10040) == 0x10040 || (Arg3 & 3) == 3) { Return (Zero - 22) }
        If (Local0 >= Zero - 4095 && (Local0 != Zero - 2 || !(Arg3 & 0x40))) { Return (Local0) }
        If (Local0 != Zero - 2 && (Arg3 & 0xC0) == 0xC0) { Return (Zero - 17) }
        Local1 = 3
        While (Local1 < FDLM && UFDL (Arg0, Local1)) { Increment (Local1) }
        If (Local1 == FDLM) { Return (Zero - 24) }
        Local3 = PALC ()
        If (!Local3) { Return (Zero - 12) }
        Local4 = SYON (Arg0, Local0, Arg1, Arg2, Arg3, Arg4)
        If (Local4 >= Zero - 4095)
        {
            PDEL (Local3)
            Return (Local4)
        }
        Local0 = Local4
        If (LPKD (Local0) && UEID (Arg0))
        {
            PDEL (Local3)
            Return (Zero - 13) // EACCES: root only
        }
        Local3 += HHDO
        // Recycled pages keep stale fields such as SKPI, which made fstat
        // report a reused directory description as a pipe.
        XCLR (Local3)
        Local2 = FDSA (Arg0, Local1)
        VREF (Local0)
        XSTQ (Local3, Local0)
        XSTQ (Local3 + 8, Zero)
        XSTQ (Local3 + 16, One)
        XSTQ (Local3 + 24, XVWD (Local0 + VNSZ, Ones))
        XSTQ (Local3 + 32, XVWD (Local0 + VNDA, Ones))
        XSTQ (Local3 + 40, Arg3 & 0x403)
        If (!XVWD (Local0 + VNTY, Ones))
        {
            If (XVWD (Local0 + VNPR, Ones) == 13)
            {
                XSTQ (Local3 + 24, PCMP (Local3, XVWD (Local0 + VNPD, Ones)))
            }
            ElseIf (LPKD (Local0))
            {
                XSTQ (Local3 + 24, LPGN (Local3, LPKD (Local0)))
            }
            Else
            {
                XSTQ (Local3 + 32, Local3 + 48)
                XSTQ (Local3 + 24, PCGE (Local0, Local3 + 48))
            }
        }
        If (Local0 == KSND)
        {
            KSHD = Zero
            KSTL = Zero
            KSEX = Zero
            KSKP = Zero
            KSOP = Local3
        }
        If (Local0 == MSND)
        {
            MSHD = Zero
            MSTL = Zero
            MSOP = Local3
        }
        XSTQ (Local2, Local3)
        FDSC (Arg0, Local1, Arg3 & 0x80000)
        Return (Local1)
    }

    Method (SYON, 6, NotSerialized)
    {
        Local0 = Arg1
        If (Local0 == Zero - 2)
        {
            Return (VCRE (Arg0, Arg2, Arg3, 0x8000 | (Arg5 & 0x1FF & ~VMSK (Arg0))))
        }
        If (Local0 == KSND)
        {
            If (!KRDY) { Return (Zero - 19) }
            If (KSOP) { Return (Zero - 16) } // EBUSY
        }
        If (Local0 == MSND)
        {
            If (!MSRD) { Return (Zero - 19) }
            If (MSOP) { Return (Zero - 16) }
        }
        Local1 = XVWD (Local0 + VNTY, Ones)
        If (DVSP (Local0)) { Return (Local0) }
        If (Local1 == 10) { Return (Zero - 40) } // ELOOP: unfollowed symlink
        If (Local1 != 4 && (Arg4 & 0x10000)) { Return (Zero - 20) }
        If (Local1 == 4 && (Arg4 & 0x243)) { Return (Zero - 21) }
        // /proc/livepatch takes writes; O_TRUNC from shell redirection is a no-op.
        If (LPKD (Local0) == 20) { Return (Local0) }
        If (((Arg4 & 3) && Local1 != 12 && !EXWR (Local0)) ||
            ((Arg4 & 0x600) && !EXWR (Local0))) { Return (Zero - 30) }
        If (Arg4 & 0x200)
        {
            Local2 = EXTR (Local0)
            If (Local2) { Return (Local2) }
        }
        Return (Local0)
    }

    Method (SYFR, 5, NotSerialized)
    {
        Local0 = UFDL (Arg0, Arg1)
        If (!Local0) { Return (Zero - 9) }
        Local1 = XVWD (Local0, Ones)
        If (Arg4 != Ones && (SKLK (Local1) || Local1 == XADR (EFND) ||
            Local1 == KSND || Local1 == MSND))
        {
            Return (Zero - 29) // ESPIPE
        }
        If (Local1 == XADR (MFND) && Arg4 != Ones) { Return (Zero - 38) }
        If (Local1 == XADR (EPND)) { Return (Zero - 22) }
        If (Local1 == XADR (EFND)) { Return (EFIO (Arg0, Local0, Arg2, Arg3, Zero)) }
        If (Local1 == XADR (SKND)) { Return (SKRW (Arg0, Local0, Arg2, Arg3, Zero)) }
        If (Local1 == XADR (INND)) { Return (INRW (Arg0, Local0, Arg2, Arg3, Zero)) }
        If (Local1 == NULD)
        {
            If ((XVWD (Local0 + 40, Ones) & 3) == One) { Return (Zero - 9) }
            Return (Zero)
        }
        If (DVSP (Local1))
        {
            If ((XVWD (Local0 + 40, Ones) & 3) == One) { Return (Zero - 9) }
            Return (DVRD (Local1, Arg0, Arg2, Arg3))
        }
        If (Local1 == XADR (MFND)) { Return (MFIO (Arg0, Local0, Arg2, Arg3, Zero)) }
        If ((XVWD (Local0 + 40, Ones) & 3) == One) { Return (Zero - 9) }
        If (Local1 == MSND) { Return (MSRR (Arg0, Arg2, Arg3)) }
        If (Local1 == KSND) { Return (KSRD (Arg0, Arg2, Arg3)) }
        If (XVWD (Local1 + VNTY, Ones) == 4) { Return (Zero - 21) } // EISDIR
        Local2 = Arg4
        If (Arg4 == Ones) { Local2 = XVWD (Local0 + 8, Ones) }
        Local3 = XVWD (Local0 + 24, Ones)
        Local5 = XVWD (Local0 + 32, Ones)
        If (XVWD (Local1 + VNMD, Ones))
        {
            Local3 = XVWD (Local1 + VNSZ, Ones)
            Local5 = XVWD (Local1 + VNDA, Ones)
        }
        If (XVWD (Local1 + VNTY, Ones) == 12) { Local3 = FBSZ }
        If (!Arg3 || Local2 >= Local3) { Return (Zero) }
        Local4 = Local3 - Local2
        If (Local4 > Arg3) { Local4 = Arg3 }
        // Regular files must not return short reads before EOF: libX11's
        // ReadInFile and others issue a single read() for st_size bytes.
        If (Local4 > 0x7FFFF000) { Local4 = 0x7FFFF000 }
        If (XVWD (Local1 + VNIN, Ones))
        {
            // Demand-paged: fill and copy a bounded stretch at a time so a
            // large read never needs the whole file resident.
            Local6 = Zero
            Local5 = Zero
            While (Local6 < Local4)
            {
                Local7 = Local4 - Local6
                If (Local7 > 0x100000) { Local7 = 0x100000 }
                Local5 = VENS (Local1, Local2 + Local6, Local7, Zero)
                If (Local5) { Break }
                If (!UCOP (Arg0, Arg2 + Local6,
                    XVWD (Local1 + VNDA, Ones) + Local2 + Local6, Local7))
                {
                    Local5 = Zero - 14
                    Break
                }
                Local6 += Local7
            }
            // A deferred disk read restarts the whole call; leave the offset.
            If (DKPD) { Return (Zero - 5) }
            If (!Local6) { Return (Local5) }
            If (Arg4 == Ones) { XSTQ (Local0 + 8, Local2 + Local6) }
            Return (Local6)
        }
        Local5 += Local2
        If (XVWD (Local1 + VNTY, Ones) == 12)
        {
            // The framebuffer is staged through the one-page FBIO buffer.
            If (Local4 > PGSZ) { Local4 = PGSZ }
            If (!FBAD || FBPP != 4) { Return (Zero - 19) }
            Local5 = XADR (FBIO)
            XFBL (Local5, FBAD + Local2, Local4)
        }
        If (!UCOP (Arg0, Arg2, Local5, Local4))
        {
            Return (Zero - 14)
        }
        If (Arg4 == Ones) { XSTQ (Local0 + 8, Local2 + Local4) }
        Return (Local4)
    }

    Method (SYLS, 4, NotSerialized)
    {
        If (SSTD (Arg0, Arg1)) { Return (Zero - 29) } // ESPIPE
        Local0 = UFDL (Arg0, Arg1)
        If (!Local0) { Return (Zero - 9) }
        If (Local0 == KSOP || Local0 == MSOP || SKLK (XVWD (Local0, Ones))) { Return (Zero - 29) }
        If (XVWD (XVWD (Local0, Ones) + VNTY, Ones) == 4)
        {
            If (Arg3 || (Arg2 >> 63)) { Return (Zero - 22) }
            XSTQ (Local0 + 8, Arg2)
            Return (Arg2)
        }
        Local1 = Arg2
        If (Arg3 == One) { Local1 += XVWD (Local0 + 8, Ones) }
        ElseIf (Arg3 == 2)
        {
            Local2 = XVWD (Local0, Ones)
            If (XVWD (Local2 + VNMD, Ones)) { Local1 += XVWD (Local2 + VNSZ, Ones) }
            Else { Local1 += XVWD (Local0 + 24, Ones) }
        }
        ElseIf (Arg3) { Return (Zero - 22) }
        If (Local1 >> 63) { Return (Zero - 22) }
        XSTQ (Local0 + 8, Local1)
        Return (Local1)
    }

    // Directory cursors start with the two dot entries.
    Method (SYGD, 4, NotSerialized)
    {
        Local0 = UFDL (Arg0, Arg1)
        If (!Local0) { Return (Zero - 9) }
        Local1 = XVWD (Local0, Ones)
        If (XVWD (Local1 + VNTY, Ones) != 4) { Return (Zero - 20) }
        Local2 = Zero
        Local3 = XADR (DENT)
        Local6 = XVWD (Local1 + VNCH, Ones)
        Local7 = 2
        If (Local1 == PCRT)
        {
            // Node IDs increase as processes are appended. Keep directory
            // cookies stable even if another process reaps an earlier PID.
            While (Local6)
            {
                If (XVWD (Local6 + VNID, Ones) + 2 > XVWD (Local0 + 8, Ones)) { Break }
                Local6 = XVWD (Local6 + VNXT, Ones)
            }
        }
        Else
        {
            While (Local6 && Local7 < XVWD (Local0 + 8, Ones))
            {
                Local6 = XVWD (Local6 + VNXT, Ones)
                Increment (Local7)
            }
        }
        While (One)
        {
            Local7 = XVWD (Local0 + 8, Ones)
            XSTQ (Local3 + 8, Local7 + One)
            If (Local7 < 2)
            {
                Local4 = XADR (DOTS)
                Local5 = Local7 + One
                Local7 = Local1
                If (Local5 == 2 && XVWD (Local1 + VNPA, Ones))
                {
                    Local7 = XVWD (Local1 + VNPA, Ones)
                }
                XSTQ (Local3, XVWD (Local7 + VNID, Ones))
                XSTQ (Local3 + 16, 4 << 16)
            }
            Else
            {
                If (!Local6) { Break }
                Local4 = XVWD (Local6 + VNNA, Ones)
                Local5 = XVWD (Local6 + VNNL, Ones)
                XSTQ (Local3, XVWD (Local6 + VNID, Ones))
                Local7 = XVWD (Local6 + VNTY, Ones)
                If (!Local7) { Local7 = 8 }
                XSTQ (Local3 + 16, Local7 << 16)
                If (Local1 == PCRT)
                {
                    XSTQ (Local3 + 8, XVWD (Local6 + VNID, Ones) + 2)
                }
                Local6 = XVWD (Local6 + VNXT, Ones)
            }
            Local7 = (19 + Local5 + One + 7) & ~7
            If (Local7 > Arg3 - Local2)
            {
                If (!Local2) { Return (Zero - 22) }
                Break
            }
            // For short names the last word overlaps d_type.
            If (Local7 > 24) { XSTQ (Local3 + Local7 - 8, Zero) }
            XSTQ (Local3 + 16, Local7 | XVWD (Local3 + 16, Ones))
            XMOV (Local3 + 19, Local4, Local5)
            XSTB (Local3 + 19 + Local5, Zero)
            If (Arg2 >= USTP || !UCOP (Arg0, Arg2 + Local2, Local3, Local7))
            {
                If (!Local2) { Return (Zero - 14) }
                Break
            }
            Local2 += Local7
            XSTQ (Local0 + 8, XVWD (Local3 + 8, Ones))
        }
        Return (Local2)
    }

    Method (VFEX, 1, NotSerialized)
    {
        If (XVWD (Arg0 + VNSZ, Ones) < 64 || VENS (Arg0, Zero, 4, Zero)) { Return (Zero) }
        Return (ELWD (XVWD (Arg0 + VNDA, Ones), Zero, 4) == 0x464C457F)
    }

    Method (SYAC, 4, NotSerialized)
    {
        If (Arg3 & ~7) { Return (Zero - 22) }
        Local0 = UENT (Arg0, Arg2, Arg1)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        If (((Arg3 & 2) && !EXWR (Local0) && !VMUT (Local0)) || ((Arg3 & One) && XVWD (Local0 + VNTY, Ones) != 4 && !VFEX (Local0) && !SBOK (Local0)))
        {
            Return (Zero - 13)
        }
        Return (Zero)
    }

    // utimensat and friends. The ext4 driver keeps no writable timestamps,
    // so succeed once the target exists (Bun's file writes set them).
    // A null path means the file of dirfd Arg1 (futimens).
    Method (SYUT, 4, NotSerialized)
    {
        If (Arg3 & ~0x1100) { Return (Zero - 22) } // AT_SYMLINK_NOFOLLOW, AT_EMPTY_PATH
        If (!Arg2)
        {
            If (UFDL (Arg0, Arg1) || SSTD (Arg0, Arg1)) { Return (Zero) }
            Return (Zero - 9)
        }
        Local0 = UPRS (Arg0, Arg2, Arg1, (Arg3 >> 7) & 2)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        Return (Zero)
    }

    Method (SYFS, 5, NotSerialized)
    {
        If (Arg4 & ~0x1100) { Return (Zero - 22) } // AT_EMPTY_PATH and AT_SYMLINK_NOFOLLOW
        Local0 = Ones
        If (Arg4 & 0x1000)
        {
            If (!Arg2) { Local0 = Zero }
            Else
            {
                If (Arg2 >= USTP) { Return (Zero - 14) }
                Local1 = UPHY (Arg0, Arg2, Zero)
                If (!Local1) { Return (Zero - 14) }
                If (!XBYT (Local1)) { Local0 = Zero }
            }
        }
        Local1 = 0x21B6 // character device, 0666
        Local2 = Zero
        Local3 = 2
        Local5 = Zero
        If (Local0 || !SSTD (Arg0, Arg1))
        {
            If (Local0)
            {
                Local0 = UPRS (Arg0, Arg2, Arg1, (Arg4 >> 7) & 2)
                If (Local0 >= Zero - 4095) { Return (Local0) }
            }
            Else
            {
                Local0 = UFDL (Arg0, Arg1)
                If (!Local0) { Return (Zero - 9) }
                If (XVWD (Local0, Ones) == XADR (MFND)) { Local2 = XVWD (Local0 + 24, Ones) }
                If (XVWD (Local0 + SKPI, Ones)) { Local5 = One }
                Local0 = XVWD (Local0, Ones)
            }
            Local1 = 0x416D // directory, 0555
            Local3 = XVWD (Local0 + VNID, Ones)
            If (XVWD (Local0 + VNTY, Ones) != 4)
            {
                Local1 = 0x8124 // regular file, 0444
                If (VFEX (Local0)) { Local1 = 0x816D } // executable ELF, 0555
                If (EXWR (Local0)) { Local1 |= 0x80 }
                If (Local0 == XADR (MFND)) { Local1 = 0x81FF }
                Else { Local2 = XVWD (Local0 + VNSZ, Ones) }
                If (XVWD (Local0 + VNTY, Ones) == 12)
                {
                    Local1 = 0x21B6 // framebuffer character device, 0666
                    Local2 = FBSZ
                }
                If (Local0 == KSND || Local0 == MSND) { Local1 = 0x2124 } // keyboard, 0444
                If (Local0 == PCSL) { Local1 = 0xA1FF }
                If (LPKD (Local0) == 19) { Local1 = 0x8100 } // /proc/kallsyms, 0400
                If (LPKD (Local0) == 20) { Local1 = 0x8180 } // /proc/livepatch, 0600
                If (SKLK (Local0)) { Local1 = 0xC1FF } // socket, 0777
            }
        }
        // LAnd evaluates both operands, so the node fields are read only
        // under a separate If: a console descriptor has no node (Local0 zero).
        Local6 = Local0 && !SKLK (Local0)
        If (Local6)
        {
            If (XVWD (Local0 + VNMD, Ones)) { Local1 = XVWD (Local0 + VNMD, Ones) }
        }
        If (Local5) { Local1 = 0x1180 } // anonymous pipe, FIFO 0600
        Local4 = XADR (USTA)
        XSTQ (Local4, Zero) // device
        XSTQ (Local4 + 8, Local3) // inode
        Local3 = One
        If (Local6)
        {
            If (!XVWD (Local0 + VNPA, Ones)) { Local3 = Zero }
        }
        XSTQ (Local4 + 16, Local3) // link count
        XSTQ (Local4 + 24, Local1) // mode and UID
        XSTQ (Local4 + 48, Local2) // size
        XSTQ (Local4 + 56, PGSZ) // preferred I/O block size
        XSTQ (Local4 + 64, (Local2 + 511) / 512)
        Local3 = 72
        While (Local3 < 120)
        {
            XSTQ (Local4 + Local3, Zero)
            Local3 += 8
        }
        If (Local6)
        {
            If (XVWD (Local0 + VNFO, Ones)) { EXSA (Local0, Local4) }
        }
        If (SFKO) { Return (Zero) } // statx converts USTA itself.
        If (!UCOP (Arg0, Arg3, Local4, SizeOf (USTA))) { Return (Zero - 14) }
        Return (Zero)
    }

    Name (SFKO, Zero) // SYFS leaves the result in USTA
    Name (SYXB, Buffer (256) {}) // Linux struct statx

    // Linux encodes dev_t as major bits 8-19 and 32-63, minor 0-7 and 20-31.
    Method (SYXD, 1, NotSerialized)
    {
        Local0 = ((Arg0 >> 8) & 0xFFF) | ((Arg0 >> 32) & 0xFFFFF000)
        Local1 = (Arg0 & 0xFF) | ((Arg0 >> 12) & 0xFFFFFF00)
        Return (Local0 | (Local1 << 32))
    }

    // statx (dirfd Arg1, path Arg2, flags Arg3, mask Arg4, buffer Arg5): the
    // basic stats from SYFS. AT_NO_AUTOMOUNT and the sync type are advisory.
    Method (SYSX, 6, NotSerialized)
    {
        If ((Arg3 & ~0x7900) || (Arg3 & 0x6000) == 0x6000) { Return (Zero - 22) }
        If (Arg4 & 0x80000000) { Return (Zero - 22) } // STATX__RESERVED
        SFKO = One
        Local0 = SYFS (Arg0, Arg1, Arg2, Zero, Arg3 & 0x1100)
        SFKO = Zero
        If (Local0) { Return (Local0) }
        Local1 = XADR (USTA)
        Local2 = XADR (SYXB)
        XMOV (Local2, XADR (EXZR), SizeOf (SYXB))
        Local3 = XVWD (Local1 + 24, Ones) // st_mode, st_uid
        // stx_mask STATX_BASIC_STATS, stx_blksize
        XSTQ (Local2, 0x7FF | ((XVWD (Local1 + 56, Ones) & 0xFFFFFFFF) << 32))
        XSTQ (Local2 + 16, (XVWD (Local1 + 16, Ones) & 0xFFFFFFFF) | (Local3 & 0xFFFFFFFF00000000))
        XSTQ (Local2 + 24, (XVWD (Local1 + 32, Ones) & 0xFFFFFFFF) | ((Local3 & 0xFFFF) << 32))
        XSTQ (Local2 + 32, XVWD (Local1 + 8, Ones)) // ino
        XSTQ (Local2 + 40, XVWD (Local1 + 48, Ones)) // size
        XSTQ (Local2 + 48, XVWD (Local1 + 64, Ones)) // blocks
        XSTQ (Local2 + 64, XVWD (Local1 + 72, Ones)) // atime
        XSTQ (Local2 + 72, XVWD (Local1 + 80, Ones) & 0xFFFFFFFF)
        XSTQ (Local2 + 96, XVWD (Local1 + 104, Ones)) // ctime
        XSTQ (Local2 + 104, XVWD (Local1 + 112, Ones) & 0xFFFFFFFF)
        XSTQ (Local2 + 112, XVWD (Local1 + 88, Ones)) // mtime
        XSTQ (Local2 + 120, XVWD (Local1 + 96, Ones) & 0xFFFFFFFF)
        XSTQ (Local2 + 128, SYXD (XVWD (Local1 + 40, Ones))) // rdev
        XSTQ (Local2 + 136, SYXD (XVWD (Local1, Ones))) // dev
        If (!UCOP (Arg0, Arg5, Local2, SizeOf (SYXB))) { Return (Zero - 14) }
        Return (Zero)
    }

    Method (SYWR, 4, NotSerialized)
    {
        Arg1 &= 0xFFFFFFFF
        Local0 = UFDL (Arg0, Arg1)
        If (Local0)
        {
            Local1 = XVWD (Local0, Ones)
            If (DVSP (Local1))
            {
                If ((XVWD (Local0 + 40, Ones) & 3) == Zero) { Return (Zero - 9) }
                If (Arg3 && !URNG (Arg0, Arg2, Arg3, Zero)) { Return (Zero - 14) }
                Return (Arg3)
            }
            If (Local1 == XADR (SKND)) { Return (SKRW (Arg0, Local0, Arg2, Arg3, One)) }
            If (Local1 == XADR (INND)) { Return (INRW (Arg0, Local0, Arg2, Arg3, One)) }
            If (Local1 == XADR (MFND)) { Return (MFIO (Arg0, Local0, Arg2, Arg3, One)) }
            If (Local1 == XADR (EPND)) { Return (Zero - 22) }
            If (Local1 == XADR (EFND)) { Return (EFIO (Arg0, Local0, Arg2, Arg3, One)) }
            If (XVWD (Local1 + VNMD, Ones) && !XVWD (Local1 + VNPA, Ones))
            {
                Return (VOWR (Arg0, Local0, Arg2, Arg3))
            }
            If (EXWR (Local1)) { Return (EXWC (Arg0, Local0, Arg2, Arg3)) }
            If (LPKD (Local1) == 20) { Return (LPWR (Arg0, Arg2, Arg3)) }
            If (!FBAD || FBPP != 4) { Return (Zero - 19) } // ENODEV
            If (XVWD (Local1 + VNTY, Ones) != 12) { Return (Zero - 9) }
            If (!FBOW) { FBOW = Local0 } // The writer owns the screen; see FPUT
            Local2 = Arg3
            If (Local2 > PGSZ) { Local2 = PGSZ }
            Local3 = XVWD (Local0 + 8, Ones)
            If (Local3 >= FBSZ) { Return (Zero) }
            If (Local2 > FBSZ - Local3) { Local2 = FBSZ - Local3 }
            If (!URNG (Arg0, Arg2, Local2, Zero)) { Return (Zero - 14) }
            If (!UCPY (Arg0, XADR (FBIO), Arg2, Local2)) { Return (Zero - 14) }
            XFBL (FBAD + Local3, XADR (FBIO), Local2)
            XSTQ (Local0 + 8, Local3 + Local2)
            Return (Local2)
        }
        If (!SSTD (Arg0, Arg1) || !Arg1) { Return (Zero - 9) } // EBADF
        Local0 = Arg3
        If (Local0 > PGSZ) { Local0 = PGSZ }
        If (!URNG (Arg0, Arg2, Local0, Zero)) { Return (Zero - 14) } // EFAULT
        // Serial output is queued and printed after the scheduler lock is
        // released; the framebuffer console still draws here.
        Local1 = Zero
        While (Local1 < Local0)
        {
            Local2 = UPHY (Arg0, Arg2 + Local1, Zero)
            If (!Local2) { Return (Zero - 14) } // EFAULT
            Local3 = PGSZ - ((Arg2 + Local1) & (PGSZ - One))
            If (Local3 > Local0 - Local1) { Local3 = Local0 - Local1 }
            XCNQ (Local2, Local3)
            If (FBAD && !FBOW)
            {
                Local4 = Local2 + Local3
                While (Local2 < Local4)
                {
                    FPUT (XBYT (Local2))
                    Increment (Local2)
                }
            }
            Local1 += Local3
        }
        Return (Local1)
    }

    Name (WIOV, Buffer (16) {}) // Linux x86-64 struct iovec

    Method (SYWV, 4, NotSerialized)
    {
        If (Arg3 > 1024) { Return (Zero - 22) } // IOV_MAX
        Local7 = UFDL (Arg0, Arg1)
        If (MSGT (Local7)) // writev sends one message
        {
            Local0 = MSGV (Arg0, Arg2, Arg3)
            If (Local0 >= Zero - 4095) { Return (Local0) }
            Return (MSGS (Arg0, Local7, Local0, Zero))
        }
        If (!URNG (Arg0, Arg2, Arg3 * 16, Zero)) { Return (Zero - 14) }
        Local0 = XADR (WIOV)
        Local1 = Zero
        While (Arg3)
        {
            If (!UCPY (Arg0, Local0, Arg2, 16))
            {
                If (Local1) { Return (Local1) }
                Return (Zero - 14)
            }
            Local2 = XVWD (Local0 + 8, Ones)
            If (Local2)
            {
                Local3 = SYWR (Arg0, Arg1, XVWD (Local0, Ones), Local2)
                If (Local3 >= Zero - 4095)
                {
                    If (Local1) { Return (Local1) }
                    Return (Local3)
                }
                Local1 += Local3
                If (Local3 < Local2) { Return (Local1) }
            }
            Arg2 += 16
            Decrement (Arg3)
        }
        If (!Local1) { Return (SYWR (Arg0, Arg1, Zero, Zero)) }
        Return (Local1)
    }

    // Complete a read from the input ring, or return Ones to block.
    Method (SYRD, 2, NotSerialized)
    {
        Local4 = XVWD (Arg1 + 8 * 8, Ones) & 0xFFFFFFFF
        If (Local4 || !SSTD (Arg0, Zero))
        {
            Return (SYFR (Arg0, Local4, XVWD (Arg1 + 9 * 8, Ones),
                XVWD (Arg1 + 12 * 8, Ones), Ones))
        }
        Local0 = XVWD (Arg1 + 12 * 8, Ones)
        If (!Local0) { Return (Zero) }
        If (!KRDY) { Return (Zero - 19) } // ENODEV
        If (Local0 > 127) { Local0 = 127 }
        Local1 = XVWD (Arg1 + 9 * 8, Ones)
        If (!URNG (Arg0, Local1, Local0, WRIT)) { Return (Zero - 14) } // EFAULT
        If (KBHD == KEND) { Return (Ones) }

        Local2 = Zero
        Local3 = Zero
        While (Local2 < Local0 && KBHD != KEND)
        {
            If (!Local2 || !((Local1 + Local2) & (PGSZ - One)))
            {
                Local3 = UPHY (Arg0, Local1 + Local2, WRIT)
                If (!Local3) { Return (Zero - 14) } // EFAULT
            }
            Local5 = XBYT (XADR (KBUF) + KBHD)
            XSTB (Local3, Local5)
            KBHD = (KBHD + One) & 127
            Increment (Local3)
            Increment (Local2)
            If (KCAN && Local5 == 0x0A) { Break }
        }
        Return (Local2)
    }

    Method (KBLK, 1, NotSerialized)
    {
        XVWD (Arg0, Zero)
        If (KRTL) { XVWD (KRTL, Arg0) }
        Else { KRHD = Arg0 }
        KRTL = Arg0
    }

    Method (KWAK, 0, NotSerialized)
    {
        While (KRHD && KBHD != KEND)
        {
            Local0 = KRHD
            KRHD = XVWD (Local0, Ones)
            If (!KRHD) { KRTL = Zero }
            Local1 = XVWD (Local0 + TSFR, Ones)
            XSTQ (Local1 + 14 * 8, SYRD (Local0, Local1))
            SQAP (Local0)
        }
    }

    // Private anonymous and file-backed mappings. File data is copied into
    // owned pages so closing the descriptor does not invalidate the mapping.
    Name (MFND, Buffer (432) {}) // Anonymous regular file vnode identity; VNSL bytes so every node field reads as zero
    Name (MFPG, 48) // Linked blocks of physical page addresses
    Name (MFMC, 56) // Number of shared mappings
    Name (MFSL, 64) // File seals

    // memfd_create flags: MFD_CLOEXEC 1, MFD_ALLOW_SEALING 2, MFD_NOEXEC_SEAL 8
    // (sealing allowed, F_SEAL_EXEC set; Firefox's shared memory uses it) and
    // MFD_EXEC 0x10. Nothing is executable through a memfd path anyway.
    Method (MFON, 3, NotSerialized)
    {
        If ((Arg2 & ~0x1B) || (Arg2 & 0x18) == 0x18) { Return (Zero - 22) }
        Local0 = Zero
        While (Local0 < 250)
        {
            If (Arg1 >= USTP || Local0 >= USTP - Arg1) { Return (Zero - 14) }
            Local1 = UPHY (Arg0, Arg1 + Local0, Zero)
            If (!Local1) { Return (Zero - 14) }
            If (!XBYT (Local1)) { Break }
            Increment (Local0)
        }
        If (Local0 == 250) { Return (Zero - 22) }
        Local0 = PALC ()
        If (!Local0) { Return (Zero - 12) }
        Local0 += HHDO
        XCLR (Local0)
        XSTQ (Local0, XADR (MFND))
        XSTQ (Local0 + 16, One)
        XSTQ (Local0 + 40, 2) // O_RDWR
        If (Arg2 & 8) { XSTQ (Local0 + MFSL, 0x20) } // F_SEAL_EXEC
        ElseIf (!(Arg2 & 2)) { XSTQ (Local0 + MFSL, One) } // F_SEAL_SEAL
        Local1 = FINS (Arg0, Local0, (Arg2 & One) << 19)
        If (Local1 >= Zero - 4095) { FREL (Local0) }
        Return (Local1)
    }

    // Each index block has a next pointer and 511 physical page slots.
    Method (MFPA, 3, NotSerialized)
    {
        Local0 = Arg0 + MFPG
        While (One)
        {
            Local1 = XVWD (Local0, Ones)
            If (!Local1)
            {
                If (!Arg2) { Return (Zero) }
                Local1 = PALC ()
                If (!Local1) { Return (Zero) }
                Local1 += HHDO
                XCLR (Local1)
                XSTQ (Local0, Local1)
            }
            If (Arg1 < 511) { Break }
            Arg1 -= 511
            Local0 = Local1
        }
        Local0 = Local1 + 8 + Arg1 * 8
        Local1 = XVWD (Local0, Ones)
        If (!Local1 && Arg2)
        {
            Local1 = PALC ()
            If (!Local1) { Return (Zero) }
            XCLR (HHDO + Local1)
            XSTQ (Local0, Local1)
        }
        Return (Local1)
    }

    // Drop backing pages from the first wholly discarded page onward.
    Method (MFTR, 2, NotSerialized)
    {
        Local0 = Arg0 + MFPG
        Local1 = XVWD (Local0, Ones)
        While (Local1 && Arg1 >= 511)
        {
            Arg1 -= 511
            Local0 = Local1
            Local1 = XVWD (Local0, Ones)
        }
        If (Arg1 && Local1)
        {
            Local2 = Local1 + 8 + Arg1 * 8
            While (Local2 < Local1 + PGSZ)
            {
                Local3 = XVWD (Local2, Ones)
                If (Local3) { PDEL (Local3) XSTQ (Local2, Zero) }
                Local2 += 8
            }
            Local0 = Local1
            Local1 = XVWD (Local0, Ones)
        }
        XSTQ (Local0, Zero)
        While (Local1)
        {
            Local2 = Local1 + 8
            While (Local2 < Local1 + PGSZ)
            {
                Local3 = XVWD (Local2, Ones)
                If (Local3) { PDEL (Local3) }
                Local2 += 8
            }
            Local2 = XVWD (Local1, Ones)
            PDEL (Local1 - HHDO)
            Local1 = Local2
        }
    }

    Method (MFDL, 1, NotSerialized)
    {
        MFTR (Arg0, Zero)
        PDEL (Arg0 - HHDO)
    }

    Name (MFLM, 0x40000000) // Maximum memfd size

    // Read or write one backing-page span at the open description's cursor.
    Method (MFIO, 5, NotSerialized)
    {
        If (!Arg3) { Return (Zero) }
        Local0 = XVWD (Arg1 + 8, Ones)
        Local1 = XVWD (Arg1 + 24, Ones)
        Local2 = Local0 & (PGSZ - One)
        Local3 = PGSZ - Local2
        If (Local3 > Arg3) { Local3 = Arg3 }
        If (Arg4)
        {
            If (Local0 >= MFLM) { Return (Zero - 27) }
            If (Local3 > MFLM - Local0) { Local3 = MFLM - Local0 }
            If (Local0 + Local3 > Local1 && (XVWD (Arg1 + MFSL, Ones) & 4))
            {
                Return (Zero - One)
            }
            If (!URNG (Arg0, Arg2, Local3, Zero)) { Return (Zero - 14) }
            Local4 = MFPA (Arg1, Local0 / PGSZ, One)
            If (!Local4) { Return (Zero - 12) }
            If (!UCPY (Arg0, HHDO + Local4 + Local2, Arg2, Local3)) { Return (Zero - 14) }
            If (Local0 + Local3 > Local1) { XSTQ (Arg1 + 24, Local0 + Local3) }
        }
        Else
        {
            If (Local0 >= Local1) { Return (Zero) }
            If (Local3 > Local1 - Local0) { Local3 = Local1 - Local0 }
            Local4 = MFPA (Arg1, Local0 / PGSZ, Zero)
            If (Local4) { Local5 = HHDO + Local4 + Local2 }
            Else
            {
                Local5 = XADR (FBIO)
                XCLR (Local5)
            }
            If (!UCOP (Arg0, Arg2, Local5, Local3)) { Return (Zero - 14) }
        }
        XSTQ (Arg1 + 8, Local0 + Local3)
        Return (Local3)
    }

    Method (MFSZ, 2, NotSerialized)
    {
        If (!Arg0) { Return (Zero - 9) }
        If (XVWD (Arg0, Ones) != XADR (MFND)) { Return (Zero - 22) }
        If (Arg1 >> 63) { Return (Zero - 22) }
        If (Arg1 > MFLM) { Return (Zero - 27) }
        Local0 = XVWD (Arg0 + 24, Ones)
        If (Arg1 < Local0)
        {
            If (XVWD (Arg0 + MFSL, Ones) & 2) { Return (Zero - One) }
            If (XVWD (Arg0 + MFMC, Ones)) { Return (Zero - 16) }
            Local1 = Arg1 & (PGSZ - One)
            If (Local1)
            {
                Local2 = MFPA (Arg0, Arg1 / PGSZ, Zero)
                If (Local2)
                {
                    While (Local1 < PGSZ)
                    {
                        XSTB (HHDO + Local2 + Local1, Zero)
                        Increment (Local1)
                    }
                }
            }
            MFTR (Arg0, (Arg1 + PGSZ - One) / PGSZ)
        }
        If (Arg1 > Local0 && (XVWD (Arg0 + MFSL, Ones) & 4))
        {
            Return (Zero - One)
        }
        XSTQ (Arg0 + 24, Arg1)
        Return (Zero)
    }

    Method (MFUM, 1, NotSerialized)
    {
        If (XVWD (Arg0 + 48, Ones) == 2) { VREL (XVWD (Arg0 + 160, Ones)) }
        Local0 = XVWD (Arg0 + 32, Ones)
        If (Local0)
        {
            XSTQ (Local0 + MFMC, XVWD (Local0 + MFMC, Ones) - One)
            FREL (Local0)
        }
    }

    // MFMP under the mm lock (see MMLK).
    Method (MFMP, 6, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QFMP (Arg0, Arg1, Arg2, Arg3, Arg4, Arg5)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QFMP, 6, NotSerialized)
    {
        Local0 = PALC ()
        If (!Local0) { Return (Zero) }
        Local1 = HHDO + Local0
        XSTQ (Local1 + 8, Arg1)
        XSTQ (Local1 + 16, Arg1)
        XSTQ (Local1 + 24, Arg3)
        XSTQ (Local1 + 32, Arg4)
        XSTQ (Local1 + 40, Arg5)
        XSTQ (Local1 + 48, Zero)
        XSTQ (Local1 + 56, Zero)
        If (!USIN (Arg0, Local0))
        {
            PDEL (Local0)
            Return (Zero)
        }
        XSTQ (Arg4 + 16, XVWD (Arg4 + 16, Ones) + One)
        XSTQ (Arg4 + MFMC, XVWD (Arg4 + MFMC, Ones) + One)
        Local2 = HHDO + XVWD (Arg0 + TSCR, Ones)
        Local3 = Arg1 + Arg2
        While (Arg1 < Local3)
        {
            Local4 = MFPA (Arg4, Arg5 / PGSZ, One)
            If (!Local4 || !VPTE (Local2, 39, Arg1, Local4 | Arg3 | PRES))
            {
                UDEL (Arg0, Local1)
                Return (Zero)
            }
            Arg1 += PGSZ
            Arg5 += PGSZ
            XSTQ (Local1 + 16, Arg1)
        }
        Return (One)
    }

    Name (SYMF, Zero) // The mmap is a read-only MAP_SHARED file mapping, copied privately
    Name (SYMV, 64) // mmap EINVAL calls still to log with all arguments
    // SYMM under the mm lock (see MMLK).
    Method (SYMM, 2, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QYMM (Arg0, Arg1)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QYMM, 2, NotSerialized)
    {
        Local0 = XVWD (Arg1 + 12 * 8, Ones) & 0xFFFFFFFF
        If (Local0 > 7) { Return (Zero - 22) } // EINVAL
        Local1 = XVWD (Arg1 + 5 * 8, Ones) & 0xFFFFFFFF
        // Accept MAP_FIXED, MAP_FIXED_NOREPLACE and advisory flags
        // (DENYWRITE, EXECUTABLE, NORESERVE, POPULATE, NONBLOCK, STACK).
        If (Local1 & ~0x13F833) { Return (Zero - 22) }
        Local1 &= 0x23
        If (Local1 != One && Local1 != 2 && Local1 != 0x22) { Return (Zero - 22) }
        SYMF = Zero
        If (Local1 == One)
        {
            Local2 = UFDL (Arg0, XVWD (Arg1 + 7 * 8, Ones) & 0xFFFFFFFF)
            If (!Local2) { Return (Zero - 9) }
            If (XVWD (Local2, Ones) != XADR (MFND))
            {
                // Without PROT_WRITE a shared file mapping reads the same
                // bytes as a private copy. Writable ones are unsupported.
                If (Local0 & 2) { Return (Zero - 19) } // ENODEV
                SYMF = One
                Local1 = 2
            }
        }
        If (Local1 == One)
        {
            Local3 = XVWD (Arg1 + 6 * 8, Ones)
            Local4 = XVWD (Arg1 + 9 * 8, Ones)
            Local5 = XVWD (Local2 + 24, Ones)
            If ((Local3 & (PGSZ - One)) || Local3 >= Local5 || Local4 > Local5 - Local3)
            {
                Return (Zero - 22)
            }
        }
        If (Local1 == 0x22 && ((XVWD (Arg1 + 7 * 8, Ones) & 0xFFFFFFFF) != 0xFFFFFFFF ||
            XVWD (Arg1 + 6 * 8, Ones))) { Return (Zero - 22) }
        If (Local1 == 2)
        {
            Local2 = UFDL (Arg0, XVWD (Arg1 + 7 * 8, Ones) & 0xFFFFFFFF)
            If (!Local2) { Return (Zero - 9) }
            If ((XVWD (Local2 + 40, Ones) & 3) == One) { Return (Zero - 9) }
            Local3 = XVWD (Local2, Ones)
            If (SKLK (Local3) || Local3 == XADR (MFND) ||
                Local3 == KSND || Local3 == MSND ||
                XVWD (Local3 + VNTY, Ones) == 12) { Return (Zero - 19) }
            If (XVWD (Local3 + VNTY, Ones) == 4) { Return (Zero - 19) }
            If (XVWD (Arg1 + 6 * 8, Ones) & (PGSZ - One)) { Return (Zero - 22) }
        }
        Local0 = XVWD (Arg1 + 9 * 8, Ones)
        If (!Local0) { Return (Zero - 22) }
        Local1 = USTP - USSZ - PGSZ
        If (Local0 > Local1 - PGSZ) { Return (Zero - 12) } // ENOMEM
        Local0 = (Local0 + PGSZ - One) & ~(PGSZ - One)
        Local2 = XVWD (Arg1 + 8 * 8, Ones) // Address
        Local3 = XVWD (Arg1 + 5 * 8, Ones) & 0x100010
        If (Local3)
        {
            If (Local2 & (PGSZ - One)) { Return (Zero - 22) }
            If (Local2 < UMMA) { Return (Zero - 1) } // EPERM, as below vm.mmap_min_addr
            If (Local2 > Local1 - Local0) { Return (Zero - 12) }
            If (Local3 == 0x100000)
            {
                // MAP_FIXED_NOREPLACE
                If (!UGAP (Arg0, Local2, Local2 + Local0)) { Return (Zero - 17) } // EEXIST
            }
            Else
            {
                Local4 = UCUT (Arg0, Local2, Local2 + Local0)
                If (Local4) { Return (Local4) }
            }
        }
        Else
        {
            // Honour a free hint, otherwise search downwards from the stack.
            Local2 = (Local2 + PGSZ - One) & ~(PGSZ - One)
            If (Local2 < UMMA || Local2 > Local1 - Local0 ||
                !UGAP (Arg0, Local2, Local2 + Local0))
            {
                Local7 = XTSC () // TEMP
                Local2 = UFND (Arg0, Local0)
                KPA1 += XTSC () - Local7 // TEMP
                If (!Local2) { Return (Zero - 12) }
            }
        }
        Local7 = XTSC () // TEMP
        Local6 = UMMP (Arg0, Arg1, Local2, Local0)
        KPA2 += XTSC () - Local7 // TEMP
        Return (Local6)
    }
    Name (KPA1, Zero) // TEMP
    Name (KPA2, Zero) // TEMP

    // One when no user range intersects [Arg1, Arg2).
    // Ranges do not overlap, so the last one starting below Arg2 ends last.
    Method (UGAP, 3, NotSerialized)
    {
        Local0 = USPR (Arg0, Arg2)
        If (!Local0) { Return (One) }
        If (XVWD (Local0 + 16, Ones) > Arg1) { Return (Zero) }
        Return (One)
    }

    // Linux's vm.mmap_min_addr (/proc/sys/vm/mmap_min_addr): no user mapping
    // starts below it, so null-pointer-relative accesses always fault. Bun's
    // ahead-of-time compiled code refuses to run without that guarantee.
    Name (UMMA, 0x10000)

    // Mappings without a usable hint grow down from the stack through this
    // zone. Hinted placements, such as a JVM heap, sit far below it.
    Name (UMLO, 0x0000400000000000)

    // Find a gap of Arg1 bytes below the stack guard, or return zero. Usually
    // the space just below the lowest mapping in the top zone is free.
    // Otherwise take the highest gap that fits, in one pass over the ranges.
    Method (UFND, 2, NotSerialized)
    {
        Local1 = USTP - USSZ - PGSZ
        Local0 = USPR (Arg0, UMLO)
        If (Local0)
        {
            Local2 = XVWD (Local0, Ones)
            If (Local2)
            {
                Local2 = XVWD (HHDO + Local2 + 8, Ones)
                If (Local2 < Local1) { Local1 = Local2 }
            }
        }
        If (Local1 >= UMLO + Arg1 && UGAP (Arg0, Local1 - Arg1, Local1)) { Return (Local1 - Arg1) }
        Local1 = USTP - USSZ - PGSZ
        Local2 = UMMA // Everything below this is mapped or excluded
        Local3 = Zero // Highest fit so far
        Local0 = XVWD (TGRL (Arg0) + TSUL, Ones)
        While (Local0)
        {
            Local4 = HHDO + Local0
            Local5 = XVWD (Local4 + 8, Ones)
            If (Local5 > Local1) { Local5 = Local1 }
            If (Local5 > Local2)
            {
                If (Local5 - Local2 >= Arg1) { Local3 = Local5 - Arg1 }
            }
            Local5 = XVWD (Local4 + 16, Ones)
            If (Local5 > Local2) { Local2 = Local5 }
            Local0 = XVWD (Local4, Ones)
        }
        If (Local1 > Local2)
        {
            If (Local1 - Local2 >= Arg1) { Local3 = Local1 - Arg1 }
        }
        Return (Local3)
    }

    // Map Arg3 bytes at the free, page-aligned address Arg2 as described by
    // the mmap frame in Arg1.
    Method (UMMP, 4, NotSerialized)
    {
        Local5 = XVWD (Arg1 + 5 * 8, Ones) & 0x23
        If (SYMF) { Local5 = 2 }
        If (Local5 == 0x22)
        {
            Return (ULZM (Arg0, Arg2, Arg3, UPFL (XVWD (Arg1 + 12 * 8, Ones) & 7)))
        }
        If (Local5 == One)
        {
            Local3 = UFDL (Arg0, XVWD (Arg1 + 7 * 8, Ones) & 0xFFFFFFFF)
            Local4 = UANO
            If (XNXE ()) { Local4 |= NOEX }
            Local5 = XVWD (Arg1 + 12 * 8, Ones) & 7
            If (Local5) { Local4 |= USER | (Local5 & WRIT) }
            If (Local5 & 4) { Local4 &= ~NOEX }
            If (MFMP (Arg0, Arg2, Arg3, Local4, Local3,
                XVWD (Arg1 + 6 * 8, Ones))) { Return (Arg2) }
            Return (Zero - 12)
        }
        If (Local5 == 2)
        {
            Local3 = UFDL (Arg0, XVWD (Arg1 + 7 * 8, Ones) & 0xFFFFFFFF)
            Local4 = XVWD (Local3, Ones)
            Local5 = XVWD (Arg1 + 6 * 8, Ones)
            Local6 = XVWD (Local3 + 24, Ones)
            Local3 = XVWD (Local3 + 32, Ones)
            If (XVWD (Local4 + VNMD, Ones))
            {
                Local6 = XVWD (Local4 + VNSZ, Ones)
                Local3 = XVWD (Local4 + VNDA, Ones)
            }
            // Disk-backed files are read page by page on first touch (QFLF).
            If (Zero && XVWD (Local4 + VNIN, Ones))
            {
                Return (ULZF (Arg0, Arg2, Arg3, UPFL (XVWD (Arg1 + 12 * 8, Ones) & 7),
                    Local4, Local5))
            }
            If (Local5 >= Local6) { Local6 = Zero }
            Else { Local6 -= Local5 }
            If (Local6 > Arg3) { Local6 = Arg3 }
            If (Local6) { Local3 += Local5 }
        }
        Else { Local3 = Zero Local6 = Zero }
        Local4 = UANO
        If (XNXE ()) { Local4 |= NOEX }
        If (UMAP (Arg0, Arg2, Arg3, Local4, Zero, Local6, Local3))
        {
            UPRT (Arg0, Arg2, Arg3, XVWD (Arg1 + 12 * 8, Ones) & 0xFFFFFFFF)
            Return (Arg2)
        }
        // UMAP may have already linked a partially populated range.
        Local7 = USAT (Arg0, Arg2)
        If (Local7) { UDEL (Arg0, Local7) }
        Return (Zero - 12)
    }

    // Only anonymous pages can change permissions. Verify the entire span first.
    // Arg3 holds PROT_READ (1), PROT_WRITE (2) and PROT_EXEC (4). x86 cannot
    // express write-only or execute-only pages, so any access implies read.
    // UPRT under the mm lock (see MMLK).
    Method (UPRT, 4, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QPRT (Arg0, Arg1, Arg2, Arg3)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QPRT, 4, NotSerialized)
    {
        If ((Arg1 & (PGSZ - One)) || Arg1 < PGSZ || Arg1 >= USTP ||
            Arg2 > USTP - Arg1 || Arg3 > 7)
        {
            Return (Zero - 22)
        }
        Local0 = Arg1 + ((Arg2 + PGSZ - One) & ~(PGSZ - One))
        Local1 = Arg1
        While (Local1 < Local0)
        {
            Local2 = UREC (Arg0, Local1)
            If (!Local2) { Return (Zero - 12) }
            If (!(XVWD (Local2 + 24, Ones) & UANO)) { Return (Zero - 12) }
            Local1 = XVWD (Local2 + 16, Ones)
        }
        // Split at both ends so lazy pages in the span get the new protection.
        Local3 = USPL (Arg0, Arg1)
        If (Local3) { Return (Local3) }
        Local3 = USPL (Arg0, Local0)
        If (Local3) { Return (Local3) }
        Local3 = UPFL (Arg3)
        Local1 = Arg1
        While (Local1 < Local0)
        {
            Local2 = UREC (Arg0, Local1)
            XSTQ (Local2 + 56, Local3)
            Local1 = XVWD (Local2 + 16, Ones)
        }
        Local1 = UNXT (Arg0, Arg1, Local0)
        While (Local1 < Local0)
        {
            Local2 = UPTE (Arg0, Local1)
            XSTQ (Local2, (XVWD (Local2, Ones) & ~(USER | WRIT | NOEX)) | Local3)
            Local1 = UNXT (Arg0, Local1 + PGSZ, Local0)
        }
        XTLB (XVWD (Arg0 + TSCR, Ones))
        Return (Zero)
    }

    // Leaf table (direct-map address) for user address Arg1, or zero when a
    // level above it is absent. Then ULSK masks the span that level covers.
    Name (ULSK, Zero)
    Method (ULTB, 2, NotSerialized)
    {
        Local0 = HHDO + XVWD (Arg0 + TSCR, Ones)
        Local1 = 39
        While (Local1 > 12)
        {
            Local2 = XVWD (Local0 + (((Arg1 >> Local1) & 0x1FF) * 8), Ones)
            If (!(Local2 & PRES) || !(Local2 & USER) || (Local2 & LARG))
            {
                ULSK = (One << Local1) - One
                Return (Zero)
            }
            Local0 = HHDO + (Local2 & PMSK)
            Local1 -= 9
        }
        Return (Local0)
    }

    // Free the owned tables above the leaf for Arg1 that are now empty,
    // from the leaf table up.
    Name (UTRB, Buffer (3 * 8) {})
    Method (UTRC, 2, NotSerialized)
    {
        Local0 = HHDO + XVWD (Arg0 + TSCR, Ones)
        Local1 = 39
        Local2 = Zero
        While (Local1 > 12)
        {
            Local3 = Local0 + (((Arg1 >> Local1) & 0x1FF) * 8)
            XSTQ (XADR (UTRB) + Local2 * 8, Local3)
            Local0 = HHDO + (XVWD (Local3, Ones) & PMSK)
            Local1 -= 9
            Increment (Local2)
        }
        While (Local2)
        {
            Decrement (Local2)
            Local3 = XVWD (XADR (UTRB) + Local2 * 8, Ones)
            Local4 = XVWD (Local3, Ones)
            If (!(Local4 & VOWN)) { Return (Zero) }
            Local5 = HHDO + (Local4 & PMSK)
            Local6 = Local5 + PGSZ
            While (Local5 < Local6)
            {
                If (XVWD (Local5, Ones)) { Return (Zero) }
                Local5 += 8
            }
            XVWD (Local3, Zero)
            XINV (Arg1)
            PDEL (Local4 & PMSK)
        }
        Return (Zero)
    }

    // Remove the present leaves in [Arg1, Arg2). Arg3 frees private pages;
    // shared pages belong to their memfd.
    Method (UCLR, 4, NotSerialized)
    {
        // Mark the leaves not present, make other CPUs running this address
        // space drop their stale TLB entries, and only then free the pages.
        // Each leaf table is looked up once and scanned in place.
        Local7 = Zero
        Local1 = Arg1
        While (Local1 < Arg2)
        {
            Local2 = ULTB (Arg0, Local1)
            If (!Local2)
            {
                Local1 = (Local1 | ULSK) + One
                Continue
            }
            Local3 = (Local1 | 0x1FFFFF) + One
            If (Local3 > Arg2) { Local3 = Arg2 }
            While (Local1 < Local3)
            {
                Local4 = Local2 + (((Local1 >> 12) & 0x1FF) * 8)
                Local5 = XVWD (Local4, Ones)
                If (Local5 & PRES)
                {
                    XSTQ (Local4, Local5 & ~PRES)
                    Local7 = One
                }
                Local1 += PGSZ
            }
        }
        If (!Local7) { Return (Zero) }
        XTLB (XVWD (Arg0 + TSCR, Ones))
        Local1 = Arg1
        While (Local1 < Arg2)
        {
            Local2 = ULTB (Arg0, Local1)
            If (!Local2)
            {
                Local1 = (Local1 | ULSK) + One
                Continue
            }
            Local0 = Local1
            Local3 = (Local1 | 0x1FFFFF) + One
            If (Local3 > Arg2) { Local3 = Arg2 }
            Local6 = Zero
            While (Local1 < Local3)
            {
                Local4 = Local2 + (((Local1 >> 12) & 0x1FF) * 8)
                Local5 = XVWD (Local4, Ones)
                If (Local5)
                {
                    XVWD (Local4, Zero)
                    XINV (Local1)
                    If (Arg3) { PDEL (Local5 & PMSK) }
                    Local6 = One
                }
                Local1 += PGSZ
            }
            If (Local6) { UTRC (Arg0, Local0) }
        }
        Return (Zero)
    }

    // Unmap [Arg1, Arg2) from every range it touches. Ranges inside the span
    // are released, ranges that overlap one end are trimmed and a range that
    // contains the span is split into two records.
    Method (UCUT, 3, NotSerialized)
    {
        // Start at the last range that begins at or below Arg1.
        Local0 = USPR (Arg0, Arg1 + One)
        While (Local0)
        {
            Local2 = XVWD (Local0 + 8, Ones)
            Local3 = XVWD (Local0 + 16, Ones)
            If (Local2 >= Arg2) { Break }
            If (Local3 > Arg1)
            {
                Local4 = Local2
                If (Local4 < Arg1) { Local4 = Arg1 }
                Local5 = Local3
                If (Local5 > Arg2) { Local5 = Arg2 }
                If (Local2 < Local4 && Local5 < Local3)
                {
                    Local6 = USPL (Arg0, Local5)
                    If (Local6) { Return (Local6) }
                    Local3 = Local5
                }
                UCLR (Arg0, Local4, Local5, !XVWD (Local0 + 32, Ones))
                If (Local4 == Local2 && Local5 == Local3)
                {
                    Local7 = XVWD (Local0, Ones)
                    USRM (Arg0, Local0)
                    MFUM (Local0)
                    PDEL (Local0 - HHDO)
                    If (!Local7) { Break }
                    Local0 = HHDO + Local7
                    Continue
                }
                If (Local4 == Local2)
                {
                    XSTQ (Local0 + 8, Local5)
                    If (XVWD (Local0 + 32, Ones))
                    {
                        XSTQ (Local0 + 40, XVWD (Local0 + 40, Ones) + Local5 - Local2)
                    }
                    If (XVWD (Local0 + 48, Ones) == 2)
                    {
                        XSTQ (Local0 + 168, XVWD (Local0 + 168, Ones) + Local5 - Local2)
                    }
                }
                Else { XSTQ (Local0 + 16, Local4) }
            }
            Local7 = XVWD (Local0, Ones)
            If (!Local7) { Break }
            Local0 = HHDO + Local7
        }
        Return (Zero)
    }

    // MADV_DONTNEED (4) and MADV_FREE (8) release the touched pages of lazy
    // ranges, which read back as zero. Other advice is accepted and ignored.
    // SYMA under the mm lock (see MMLK).
    Method (SYMA, 4, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QYMA (Arg0, Arg1, Arg2, Arg3)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QYMA, 4, NotSerialized)
    {
        If ((Arg1 & (PGSZ - One)) || Arg1 >= USTP || Arg2 > USTP - Arg1) { Return (Zero - 22) }
        If (Arg3 != 4 && Arg3 != 8) { Return (Zero) }
        Local0 = Arg1 + ((Arg2 + PGSZ - One) & ~(PGSZ - One))
        Local2 = USPR (Arg0, Arg1 + One)
        While (Local2)
        {
            Local3 = XVWD (Local2 + 8, Ones)
            Local4 = XVWD (Local2 + 16, Ones)
            If (Local3 >= Local0) { Break }
            If (XVWD (Local2 + 48, Ones) && Local4 > Arg1)
            {
                If (Local3 < Arg1) { Local3 = Arg1 }
                If (Local4 > Local0) { Local4 = Local0 }
                UCLR (Arg0, Local3, Local4, One)
            }
            Local1 = XVWD (Local2, Ones)
            If (!Local1) { Break }
            Local2 = HHDO + Local1
        }
        Return (Zero)
    }

    // mremap for lazy anonymous ranges: shrink, grow in place, or move the
    // present pages to a new range (MREMAP_MAYMOVE, optionally MREMAP_FIXED).
    // Other mappings report ENOMEM so callers fall back to copying.
    // SYMR under the mm lock (see MMLK).
    Method (SYMR, 2, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QYMR (Arg0, Arg1)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QYMR, 2, NotSerialized)
    {
        Local0 = XVWD (Arg1 + 8 * 8, Ones)  // Old address
        Local1 = (XVWD (Arg1 + 9 * 8, Ones) + PGSZ - One) & ~(PGSZ - One) // Old size
        Local2 = (XVWD (Arg1 + 12 * 8, Ones) + PGSZ - One) & ~(PGSZ - One) // New size
        Local3 = XVWD (Arg1 + 5 * 8, Ones) & 0xFFFFFFFF // Flags
        Local4 = USTP - USSZ - PGSZ
        // The main stack is mapped but cannot be remapped. musl's
        // pthread_getattr_np probes down it until it gets another error.
        If (Local0 >= USTP - USSZ && Local0 < USTP) { Return (Zero - 12) }
        If ((Local0 & (PGSZ - One)) || (Local3 & ~3) || Local3 == 2 || !Local2 ||
            Local0 < PGSZ || Local0 > Local4 || Local1 > Local4 - Local0 || Local2 > Local4)
        {
            Return (Zero - 22)
        }
        Local5 = UREC (Arg0, Local0)
        If (!Local5) { Return (Zero - 14) } // EFAULT
        If (XVWD (Local5 + 48, Ones) != One || XVWD (Local5 + 16, Ones) < Local0 + Local1)
        {
            Return (Zero - 12)
        }
        If (Local3 != 3)
        {
            If (Local2 <= Local1)
            {
                Local6 = UCUT (Arg0, Local0 + Local2, Local0 + Local1)
                If (Local6) { Return (Local6) }
                Return (Local0)
            }
            If (XVWD (Local5 + 16, Ones) == Local0 + Local1 && Local2 <= Local4 - Local0 &&
                UGAP (Arg0, Local0 + Local1, Local0 + Local2))
            {
                XSTQ (Local5 + 16, Local0 + Local2)
                Return (Local0)
            }
            If (!(Local3 & One)) { Return (Zero - 12) }
            Local6 = UFND (Arg0, Local2)
            If (!Local6) { Return (Zero - 12) }
        }
        Else
        {
            Local6 = XVWD (Arg1 + 7 * 8, Ones) // New address
            If (Local6 < UMMA && !(Local6 & (PGSZ - One))) { Return (Zero - 1) } // EPERM
            If ((Local6 & (PGSZ - One)) || Local6 < UMMA || Local6 > Local4 - Local2 ||
                (Local6 < Local0 + Local1 && Local6 + Local2 > Local0)) { Return (Zero - 22) }
            Local7 = UCUT (Arg0, Local6, Local6 + Local2)
            If (Local7) { Return (Local7) }
            Local5 = UREC (Arg0, Local0)
        }
        Local7 = ULZM (Arg0, Local6, Local2, XVWD (Local5 + 56, Ones))
        If (Local7 != Local6) { Return (Local7) }
        // Move the present leaves without copying, then drop the old range.
        If (Local2 < Local1) { Local1 = Local2 }
        Local3 = HHDO + XVWD (Arg0 + TSCR, Ones)
        Local4 = UNXT (Arg0, Local0, Local0 + Local1)
        While (Local4 < Local0 + Local1)
        {
            Local7 = XVWD (UPTE (Arg0, Local4), Ones)
            VRMV (Local3, 39, Local4, Zero)
            If (!VPTE (Local3, 39, Local6 + Local4 - Local0, Local7))
            {
                PDEL (Local7 & PMSK)
            }
            Local4 = UNXT (Arg0, Local4 + PGSZ, Local0 + Local1)
        }
        XTLB (XVWD (Arg0 + TSCR, Ones))
        Local7 = UCUT (Arg0, Local0,
            Local0 + ((XVWD (Arg1 + 9 * 8, Ones) + PGSZ - One) & ~(PGSZ - One)))
        If (Local7) { Return (Local7) }
        Return (Local6)
    }

    // Unmapping addresses that hold no mapping succeeds, as on Linux.
    // SYMU under the mm lock (see MMLK).
    Method (SYMU, 3, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QYMU (Arg0, Arg1, Arg2)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QYMU, 3, NotSerialized)
    {
        If ((Arg1 & (PGSZ - One)) || Arg1 < PGSZ || Arg1 >= USTP ||
            !Arg2 || Arg2 > USTP - Arg1) { Return (Zero - 22) }
        Return (UCUT (Arg0, Arg1, Arg1 + ((Arg2 + PGSZ - One) & ~(PGSZ - One))))
    }

    Method (VBRD, 1, NotSerialized)
    {
        VBIX = Arg0
        Return (VBDT)
    }

    // Verify that the boot framebuffer is the first page of QEMU Standard VGA.
    // Map two additional scanout pages in its PCI framebuffer aperture.
    Method (FBFP, 0, NotSerialized)
    {
        FBCK = One
        If (FBPP != 4 || FBRD != 16 || FBGR != 8 || FBBL ||
            FBPT != FBWD * 4 || FBAD < HHDO) { Return (Zero) }
        Local0 = Zero
        While (Local0 < 32)
        {
            Local1 = 0x80000000 | (Local0 << 11)
            PCIX = Local1
            If (PCDT == 0x11111234)
            {
                PCIX = Local1 + 4
                If (!(PCDT & 2)) { Return (Zero) }
                PCIX = Local1 + 0x10
                Local2 = PCDT
                If ((Local2 & 7) || (Local2 & ~0xF) != FBAD - HHDO) { Return (Zero) }
                Break
            }
            Increment (Local0)
        }
        If (Local0 == 32 || VBRD (Zero) != 0xB0C5 || !(VBRD (4) & One) ||
            VBRD (One) != FBWD || VBRD (2) != FBHT || VBRD (3) != 32 ||
            VBRD (6) != FBWD || VBRD (8) || VBRD (9)) { Return (Zero) }

        Local3 = FBHT
        While ((Local3 * FBPT) & (PGSZ - One)) { Increment (Local3) }
        Local4 = Local3 * FBPT
        Local5 = VBRD (0xA) << 16
        If (Local3 > 0x7FFF || Local4 + FBSZ > Local5) { Return (Zero) }
        // Flip between pages one and two when they fit, so page zero keeps the
        // console. Otherwise (1920x1080 in 16 MiB) flip between pages zero and
        // one: the console stops drawing while the client owns the screen.
        FBPB = One
        If (Local4 * 2 + FBSZ > Local5) { FBPB = Zero }

        Local2 = (Local2 & ~0xF) + Local4 * FBPB
        Local5 = Local4 + FBSZ
        Local7 = FBCA ()
        Local6 = Zero
        While (Local6 < Local5)
        {
            If (!VMAP (FBVA + Local6, Local2 + Local6, Local7))
            {
                While (Local6)
                {
                    Local6 -= PGSZ
                    VRMV (HHDO + XCR3 (), 39, FBVA + Local6, Zero)
                }
                Return (Zero)
            }
            Local6 += PGSZ
        }
        FBYT = Local3
        Return (One)
    }

    // Use a firmware-provided write-combining PAT entry when available.
    Method (FBCA, 0, NotSerialized)
    {
        Local0 = XMSR (0x277, Ones)
        Local1 = Zero
        Local2 = 0x18 // Fall back to the legacy uncacheable PAT entry.
        While (Local1 < 8)
        {
            If ((Local0 & 0xFF) == One)
            {
                Local2 = ((Local1 & 3) << 3) | ((Local1 & 4) << 5)
                Break
            }
            Local0 >>= 8
            Increment (Local1)
        }
        If (XNXE ()) { Local2 |= NOEX }
        Return (WRIT | Local2)
    }

    // Copy a strided rectangle whose bounds FBPR has checked. Source
    // addresses only advance, so rows can share the last page translation.
    Method (FBRC, 5, NotSerialized)
    {
        Local0 = Zero // End of the cached user page
        Local1 = Zero // Direct-map address of the cached page
        While (Arg4)
        {
            Local2 = Arg2
            Local3 = Arg2 + Arg3
            While (Local2 < Local3)
            {
                If (Local2 >= Local0)
                {
                    Local4 = Local2 & ~(PGSZ - One)
                    Local1 = UPHY (Arg0, Local4, Zero)
                    If (!Local1) { Return (Zero) }
                    Local0 = Local4 + PGSZ
                }
                Local4 = Local3
                If (Local0 < Local4) { Local4 = Local0 }
                XFBD (Arg1 + Local2 - Arg2,
                    Local1 + (Local2 & (PGSZ - One)), Local4 - Local2)
                Local2 = Local4
            }
            Arg1 += FBPT
            Arg2 += FBPT
            Decrement (Arg4)
        }
        Return (One)
    }

    // Like UCPY into the scanout, but only queue the spans: XFBX copies them
    // after the user pages are translated, with the scheduler lock dropped.
    Method (FBUC, 4, NotSerialized)
    {
        If (!URNG (Arg0, Arg2, Arg3, Zero)) { Return (Zero) }
        While (Arg3)
        {
            Local0 = UPHY (Arg0, Arg2, Zero)
            If (!Local0) { Return (Zero) }
            Local1 = PGSZ - (Arg2 & (PGSZ - One))
            If (Local1 > Arg3) { Local1 = Arg3 }
            XFBD (Arg1, Local0, Local1)
            Arg1 += Local1
            Arg2 += Local1
            Arg3 -= Local1
        }
        Return (One)
    }

    // Decode a packed rectangle and queue its copy into the selected back buffer.
    Method (FBCR, 4, NotSerialized)
    {
        Local0 = Arg3 & 0xFFFF
        Local1 = (Arg3 >> 16) & 0xFFFF
        Local2 = (Arg3 >> 32) & 0xFFFF
        Local3 = Arg3 >> 48
        If (Local0 >= Local2 || Local1 >= Local3 || Local2 > FBWD || Local3 > FBHT)
        {
            Return (Zero - 22)
        }
        Local4 = Local1 * FBPT + Local0 * 4
        Local5 = (Local2 - Local0) * 4
        If (Local5 == FBPT)
        {
            If (!FBUC (Arg0, Arg1 + Local4, Arg2 + Local4, (Local3 - Local1) * FBPT))
            {
                Return (Zero - 14)
            }
        }
        ElseIf (!FBRC (Arg0, Arg1 + Local4, Arg2 + Local4, Local5, Local3 - Local1))
        {
            Return (Zero - 14)
        }
        Return (Zero)
    }

    Name (FBBZ, Zero) // Description whose present is copying unlocked
    Method (FBPR, 4, NotSerialized)
    {
        If (!FBCK) { FBFP () }
        If (!FBYT) { Return (Zero - 25) } // ENOTTY, use ordinary fbdev writes
        If (FBOW && FBOW != Arg1) { Return (Zero - 16) } // EBUSY
        Local0 = One
        If (FBPG == One) { Local0 = 2 }
        If (Arg3 == 3)
        {
            If (!FBPG || FBOW != Arg1) { Return (Zero - 25) }
            Local0 = FBPG
        }
        Local1 = FBVA + (Local0 - One) * FBYT * FBPT
        If (Arg3)
        {
            If (!UCPY (Arg0, XADR (FBRQ), Arg2, SizeOf (FBRQ))) { Return (Zero - 14) }
            Local2 = XVWD (XADR (FBRQ), Ones)
            If (Local2 < PGSZ || Local2 >= USTP || FBSZ > USTP - Local2)
            {
                Return (Zero - 14)
            }

            Local3 = XADR (FBRQ) + 8
            Local4 = One
            If (Arg3 >= 2)
            {
                Local4 = XVWD (Local3, Ones)
                If (!Local4 || Local4 > FBRM) { Return (Zero - 22) }
                Local3 = XADR (FBRL)
                If (!UCPY (Arg0, Local3, Arg2 + SizeOf (FBRQ), Local4 * 8))
                {
                    Return (Zero - 14)
                }
            }
            While (Local4)
            {
                Local5 = FBCR (Arg0, Local1, Local2, XVWD (Local3, Ones))
                If (Local5)
                {
                    XFBX ()
                    Return (Local5)
                }
                Local3 += 8
                Decrement (Local4)
            }
        }
        ElseIf (!FBUC (Arg0, Local1, Arg2, FBSZ))
        {
            XFBX ()
            Return (Zero - 14)
        }
        // Copy the queued spans with the scheduler lock dropped. Only
        // integers are live across it. A close of this description during
        // the copy clears FBBZ, so a stale pointer never becomes the owner.
        FBBZ = Arg1
        XFBX ()
        If (FBBZ != Arg1) { Return (Zero - 9) } // EBADF
        FBBZ = Zero
        If (FBOW && FBOW != Arg1) { Return (Zero - 16) } // EBUSY

        // The visible page already has this scanout offset.
        If (Arg3 == 3) { Return (Zero) }
        Local2 = (Local0 + FBPB - One) * FBYT
        VBIX = 9
        VBDT = Local2
        If (VBDT != Local2)
        {
            VBDT = Zero
            FBYT = Zero
            FBPG = Zero
            FBOW = Zero
            Return (Zero - 25)
        }
        FBPG = Local0
        FBOW = Arg1
        Return (Zero)
    }

    Method (SYIO, 4, NotSerialized)
    {
        Local0 = UFDL (Arg0, Arg1)
        If (!Local0 && !SSTD (Arg0, Arg1))
        {
            Return (Zero - 9) // EBADF
        }
        If (Local0)
        {
            If (XVWD (Local0, Ones) == XADR (INND)) { Return (INIC (Arg0, Local0, Arg2, Arg3)) }
        }
        // Requests Linux handles for every descriptor type (do_vfs_ioctl).
        // Rust's Command::output() sets FIONBIO on its stdout/stderr pipes
        // and panics if it fails.
        If (Arg2 == 0x5450 || Arg2 == 0x5451) // FIONCLEX, FIOCLEX
        {
            If (Local0) { FDSC (Arg0, Arg1, Arg2 == 0x5451) }
            Return (Zero)
        }
        If (Arg2 == 0x5421) // FIONBIO
        {
            If (!UCPY (Arg0, XADR (INAL), Arg3, 4)) { Return (Zero - 14) }
            If (!Local0) { Return (Zero) } // the implicit console ignores it
            Local1 = SYFC (Arg0, Arg1, 3, Zero) // F_GETFL
            If (Local1 >= 0x8000000000000000) { Return (Local1) }
            Local1 &= ~0x800
            If (ELWD (XADR (INAL), Zero, 4)) { Local1 |= 0x800 }
            Local1 = SYFC (Arg0, Arg1, 4, Local1) // F_SETFL
            // Regular files keep only O_APPEND in F_SETFL; that is not an error.
            If (Local1 == Zero - 22) { Return (Zero) }
            Return (Local1)
        }
        If (Local0)
        {
            If (XVWD (Local0, Ones) == XADR (SKND))
            {
                // Interface ioctls work on any socket, as on Linux.
                If ((Arg2 >> 8) == 0x89) { Return (NIFI (Arg0, Arg2, Arg3)) }
                If (Arg2 == 0x54F0 || XVWD (Local0 + STTY, Ones))
                {
                    Return (STIO (Arg0, Local0, Arg2, Arg3))
                }
            }
        }
        If (Arg2 == 0x5413)
        {
            // musl isatty() treats a successful TIOCGWINSZ as proof of a
            // terminal. Terminal socket descriptors were handled by STIO
            // above; anonymous pipes must not fall through to the console
            // size response, even when dup2 placed one on stdin/stdout.
            If (Local0)
            {
                If (XVWD (Local0 + SKPI, Ones)) { Return (Zero - 25) } // ENOTTY
            }
            If (!URNG (Arg0, Arg3, 8, WRIT)) { Return (Zero - 14) }
            Local0 = 25 | (80 << 16)
            If (FBAD) { Local0 = FBRS | (FBCS << 16) }
            Local1 = Zero
            While (Local1 < 8)
            {
                XSTB (UPHY (Arg0, Arg3 + Local1, WRIT), Local0 & 0xFF)
                Local0 >>= 8
                Increment (Local1)
            }
            Return (Zero)
        }
        If (Arg1 < 3) { Return (Zero - 25) } // ENOTTY
        Local0 = UFDL (Arg0, Arg1)
        If (Local0) { Local1 = XVWD (XVWD (Local0, Ones) + VNTY, Ones) } // LOr evaluates both operands
        If (!Local0 || Local1 != 12)
        {
            Return (Zero - 25) // ENOTTY
        }
        // Private fbdev requests. 46F2 flips a rectangle list, 46F3 updates it in place.
        // 46F0 takes packed pixels, 46F1 takes a
        // pointer and an exclusive-end rectangle for the next scanout page.
        If (Arg2 >= 0x46F0 && Arg2 <= 0x46F3)
        {
            Return (FBPR (Arg0, Local0, Arg3, Arg2 - 0x46F0))
        }
        If (Arg2 == 0x4600)
        {
            If (!FBAD || FBPP != 4) { Return (Zero - 19) } // ENODEV
            If (!URNG (Arg0, Arg3, SizeOf (FBVS), WRIT)) { Return (Zero - 14) }
            Local1 = (FBWD & 0xFFFFFFFF) | (FBHT << 32)
            XSTQ (XADR (FBVS), Local1)
            XSTQ (XADR (FBVS) + 8, Local1)
            XSTQ (XADR (FBVS) + 24, 32)
            XSTQ (XADR (FBVS) + 32, FBRD | (8 << 32))
            XSTQ (XADR (FBVS) + 40, FBGR << 32)
            XSTQ (XADR (FBVS) + 48, 8)
            XSTQ (XADR (FBVS) + 56, FBBL | (8 << 32))
            If (!UCOP (Arg0, Arg3, XADR (FBVS), SizeOf (FBVS))) { Return (Zero - 14) }
            Return (Zero)
        }
        If (Arg2 == 0x4602)
        {
            If (!FBAD || FBPP != 4) { Return (Zero - 19) } // ENODEV
            If (!URNG (Arg0, Arg3, SizeOf (FBFS), WRIT)) { Return (Zero - 14) }
            XMOV (XADR (FBFS), XADR (FBNM), SizeOf (FBNM))
            XSTQ (XADR (FBFS) + 24, FBSZ & 0xFFFFFFFF)
            XSTQ (XADR (FBFS) + 32, 2 << 32)
            XSTQ (XADR (FBFS) + 40, Zero)
            XSTQ (XADR (FBFS) + 48, FBPT)
            If (!UCOP (Arg0, Arg3, XADR (FBFS), SizeOf (FBFS))) { Return (Zero - 14) }
            Return (Zero)
        }
        Return (Zero - 25) // ENOTTY
    }

    // SYSCALL frames use the same register order as the timer frame.
    // Allocate a process record separately so zombies hold no task memory.
    Method (PRAL, 3, NotSerialized)
    {
        Local0 = PALC ()
        If (!Local0) { Return (Zero) }
        Local0 += HHDO
        XCLR (Local0)
        XSTQ (Local0, PRHD)
        XSTQ (Local0 + PRTK, Arg0)
        XSTQ (Local0 + PRID, Arg1)
        XSTQ (Local0 + PRPA, Arg2)
        XSTQ (Local0 + PRBT, MNOW () / 10000000)
        // The boot process leads its own session and group; children inherit.
        XSTQ (Local0 + PRPG, Arg1)
        XSTQ (Local0 + PRSI, Arg1)
        If (Arg2)
        {
            XMOV (Local0 + PRNL, Arg2 + PRNL, PRCM - PRNL + XVWD (Arg2 + PRCL, Ones))
            XSTQ (Local0 + PRXV, XVWD (Arg2 + PRXV, Ones))
            XSTQ (Local0 + PRPG, XVWD (Arg2 + PRPG, Ones))
            XSTQ (Local0 + PRSI, XVWD (Arg2 + PRSI, Ones))
        }
        If (!PCPD (Local0))
        {
            PDEL (Local0 - HHDO)
            Return (Zero)
        }
        XSTQ (Arg0 + TSPR, Local0)
        PRHD = Local0
        Return (Local0)
    }

    Method (PRDL, 1, NotSerialized)
    {
        PCDE (Arg0)
        Local0 = PRHD
        Local1 = Zero
        While (Local0 != Arg0)
        {
            Local1 = Local0
            Local0 = XVWD (Local0, Ones)
        }
        Local2 = XVWD (Arg0, Ones)
        If (Local1) { XSTQ (Local1, Local2) }
        Else { PRHD = Local2 }
        PDEL (Arg0 - HHDO)
    }

    // Clone private mappings eagerly, preserving range boundaries and permissions.
    // UCLN under the mm lock (see MMLK).
    Method (UCLN, 2, NotSerialized)
    {
        Local7 = XSBN (MMLK)
        Local6 = QCLN (Arg0, Arg1)
        If (Local7) { XSBU (MMLK) }
        Return (Local6)
    }

    Method (QCLN, 2, NotSerialized)
    {
        Local0 = PALC ()
        If (!Local0) { Return (Zero) }
        XCLR (HHDO + Local0)
        XSTQ (Arg1 + TSCR, Local0)
        Local0 = XVWD (TGRL (Arg0) + TSUL, Ones)
        While (Local0)
        {
            Local1 = HHDO + Local0
            Local2 = XVWD (Local1 + 8, Ones)
            Local3 = XVWD (Local1 + 16, Ones)
            Local4 = XVWD (Local1 + 32, Ones)
            If (!Local3) // The sentinel; the child's list gets its own.
            {
                Local0 = XVWD (Local1, Ones)
                Continue
            }
            If (Local4)
            {
                If (!MFMP (Arg1, Local2, Local3 - Local2, XVWD (Local1 + 24, Ones),
                    Local4, XVWD (Local1 + 40, Ones))) { Return (Zero) }
                While (Local2 < Local3)
                {
                    Local4 = UPTE (Arg0, Local2)
                    Local5 = UPTE (Arg1, Local2)
                    XSTQ (Local5, XVWD (Local4, Ones))
                    Local2 += PGSZ
                }
                Local0 = XVWD (Local1, Ones)
                Continue
            }
            // Copy the record, then only the pages that are present.
            Local5 = PALC ()
            If (!Local5) { Return (Zero) }
            XMOV (HHDO + Local5, Local1, URSZ)
            If (!USIN (Arg1, Local5))
            {
                PDEL (Local5)
                Return (Zero)
            }
            If (XVWD (Local1 + 48, Ones) == 2)
            {
                XSTQ (HHDO + Local5 + 160, XVWD (Local1 + 160, Ones))
                XSTQ (HHDO + Local5 + 168, XVWD (Local1 + 168, Ones))
                VREF (XVWD (Local1 + 160, Ones))
            }
            Local4 = UNXT (Arg0, Local2, Local3)
            While (Local4 < Local3)
            {
                Local6 = XVWD (UPTE (Arg0, Local4), Ones)
                Local7 = PALC ()
                If (!Local7) { Return (Zero) }
                XMOV (HHDO + Local7, HHDO + (Local6 & PMSK), PGSZ)
                If (!VPTE (HHDO + XVWD (Arg1 + TSCR, Ones), 39, Local4,
                    Local7 | (Local6 & ~PMSK)))
                {
                    PDEL (Local7)
                    Return (Zero)
                }
                Local4 = UNXT (Arg0, Local4 + PGSZ, Local3)
            }
            Local0 = XVWD (Local1, Ones)
        }
        Local2 = USTP - USSZ
        While (Local2 < USTP)
        {
            Local4 = UPTE (Arg0, Local2)
            If (Local4)
            {
                Local5 = USPG (Arg1, Local2)
                If (!Local5) { Return (Zero) }
                XMOV (Local5, HHDO + (XVWD (Local4, Ones) & PMSK), PGSZ)
            }
            Local2 += PGSZ
        }
        Return (One)
    }

    // Only one task can run in this address space across vfork. Move its
    // ownership with the range list and stack accounting so either can change.
    Method (UMOV, 2, NotSerialized)
    {
        XMOV (Arg1 + TSUL, TGRL (Arg0) + TSUL, 16)
        XMOV (Arg1 + TSKG, Arg0 + TSKG, 16)
        XSTQ (TGRL (Arg0) + TSUL, Zero)
        XSTQ (Arg0 + TSCR, Zero)
        XSTQ (Arg0 + TSKG, Zero)
        XSTQ (Arg0 + TSSG, Zero)
    }

    Method (VFRE, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSVP, Ones)
        If (Local0)
        {
            UMOV (Arg0, Local0)
            XSTQ (Arg0 + TSVP, Zero)
            SQAP (Local0)
        }
    }

    // Arg3, when nonzero, is the child's new user stack pointer (clone).
    Method (SYFK, 4, NotSerialized)
    {
        If (PNID > 0x7FFFFFFF) { Return (Zero - 11) } // EAGAIN
        Local0 = STAL ()
        If (!Local0) { Return (Zero - 12) }
        Local1 = Local0 + TSIZ - 20 * 8
        If (!FDTA (Local0))
        {
            SDEL (Local0)
            Return (Zero - 12)
        }
        If ((!Arg2 && !UCLN (Arg0, Local0)) ||
            !PRAL (Local0, PNID, XVWD (Arg0 + TSPR, Ones)))
        {
            SDEL (Local0)
            Return (Zero - 12)
        }
        XMOV (Local1, Arg1, 20 * 8)
        XMOV (Local0 + TSFX, Arg0 + TSFX, PGSZ)
        XMOV (Local0 + TSAC, TGRL (Arg0) + TSAC, 64 * 32)
        XSTQ (Local0 + TSMA, XVWD (Arg0 + TSMA, Ones))
        XMOV (Local0 + TSAS, Arg0 + TSAS, 24)
        XSTQ (Local0 + TSFR, Local1)
        XSTQ (Local1 + 14 * 8, Zero) // Child's syscall result
        If (Arg3) { XSTQ (Local1 + 18 * 8, Arg3) } // Child's RSP
        XSTQ (Local0 + TSFS, XVWD (Arg0 + TSFS, Ones))
        XSTQ (Local0 + TSGS, XVWD (Arg0 + TSGS, Ones))
        XSTQ (Local0 + TSCL, XVWD (TGRL (Arg0) + TSCL, Ones))
        XSTQ (Local0 + TSSS, XVWD (TGRL (Arg0) + TSSS, Ones))
        XSTQ (Local0 + TSWD, VCWD (Arg0))
        VREF (VCWD (Arg0))
        XSTQ (Local0 + TSUM, XVWD (TGRL (Arg0) + TSUM, Ones))
        Local5 = XVWD (TGRL (Arg0) + TSFD, Ones)
        Local6 = XVWD (Local0 + TSFD, Ones)
        Local2 = Zero
        While (Local5 && Local2 < FDLM * 8)
        {
            Local3 = XVWD (Local5 + Local2, Ones)
            If (Local3)
            {
                XSTQ (Local3 + 16, XVWD (Local3 + 16, Ones) + One)
                XSTQ (Local6 + Local2, Local3)
            }
            Local2 += 8
        }
        If (Local5) { XMOV (Local6 + FDLM * 8, Local5 + FDLM * 8, FDLM / 8) }
        Local4 = PNID
        Increment (PNID)
        If (Arg2)
        {
            UMOV (Arg0, Local0)
            XSTQ (Local0 + TSVP, Arg0)
            XSTQ (Arg1 + 14 * 8, Local4)
        }
        SQAP (Local0)
        Return (Local4)
    }

    // Return Ones when a matching child exists and the caller must block.
    Method (SYWT, 2, NotSerialized)
    {
        // A blocked call still holds its number in RAX; waitid shares the wakeup.
        If (XVWD (Arg1 + 14 * 8, Ones) == 247) { Return (SYWI (Arg0, Arg1)) }
        Local0 = XVWD (Arg1 + 8 * 8, Ones) & 0xFFFFFFFF
        Local1 = XVWD (Arg1 + 12 * 8, Ones) & 0xFFFFFFFF
        // WNOHANG, WUNTRACED, WCONTINUED, __WNOTHREAD, __WALL and __WCLONE
        If (Local1 & ~0xE000000B) { Return (Zero - 22) }
        Local2 = XVWD (Arg0 + TSPR, Ones)
        Local3 = PRHD
        Local4 = Zero
        While (Local3)
        {
            If (XVWD (Local3 + PRPA, Ones) == Local2 && WMAT (Local2, Local3, Local0))
            {
                Local4 = One
                Local5 = WIEV (Local3, (Local1 & 0xA) | 4)
                If (Local5)
                {
                    Local6 = Local5 & 0xFF
                    If (Local6 == 5) { Local6 = (Local5 & 0xFF00) | 0x7F }
                    ElseIf (Local6 == 6) { Local6 = 0xFFFF }
                    Else { Local6 = XVWD (Local3 + PRST, Ones) }
                    // On a fault, leave the event for another wait.
                    If (!WSTO (Arg0, Arg1, Local6)) { Return (Zero - 14) }
                    Local5 = XVWD (Local3 + PRID, Ones)
                    WICN (Local3)
                    Return (Local5)
                }
            }
            Local3 = XVWD (Local3, Ones)
        }
        If (!Local4) { Return (Zero - 10) } // ECHILD
        If (Local1 & One) { Return (Zero) }
        Return (Ones)
    }

    // wait4's status and rusage stores; Zero on a fault.
    Method (WSTO, 3, NotSerialized)
    {
        Local0 = XVWD (Arg1 + 9 * 8, Ones)
        Local1 = XVWD (Arg1 + 5 * 8, Ones)
        If (Local0)
        {
            If (!URNG (Arg0, Local0, SizeOf (WSTA), WRIT)) { Return (Zero) }
        }
        If (Local1)
        {
            If (!URNG (Arg0, Local1, SizeOf (WRUS), WRIT)) { Return (Zero) }
        }
        If (Local0)
        {
            WVAL = Arg2
            If (!UCOP (Arg0, Local0, XADR (WSTA), SizeOf (WSTA))) { Return (Zero) }
        }
        If (Local1)
        {
            If (!UCOP (Arg0, Local1, XADR (WRUS), SizeOf (WRUS))) { Return (Zero) }
        }
        Return (One)
    }

    // Whether child record Arg1 matches wait4's pid Arg2 for parent record Arg0:
    // -1 any child, 0 the caller's group, below -1 that group, else that PID.
    Method (WMAT, 3, NotSerialized)
    {
        If (Arg2 == 0xFFFFFFFF) { Return (One) }
        If (!Arg2) { Return (XVWD (Arg1 + PRPG, Ones) == XVWD (Arg0 + PRPG, Ones)) }
        If (Arg2 > 0x7FFFFFFF) { Return (XVWD (Arg1 + PRPG, Ones) == 0x100000000 - Arg2) }
        Return (XVWD (Arg1 + PRID, Ones) == Arg2)
    }

    // waitid's P_ALL, P_PID and P_PGID selection.
    Method (WIDM, 3, NotSerialized)
    {
        If (!Arg1) { Return (One) }
        If (Arg1 == One) { Return (XVWD (Arg0 + PRID, Ones) == Arg2) }
        Return (XVWD (Arg0 + PRPG, Ones) == Arg2)
    }

    // The event child record Arg0 can report under waitid options Arg1
    // (WSTOPPED 2, WEXITED 4, WCONTINUED 8): a CLD_* code in bits 0-7 and
    // si_status in bits 8-15, or Zero.
    Method (WIEV, 2, NotSerialized)
    {
        If (!XVWD (Arg0 + PRTK, Ones))
        {
            If (!(Arg1 & 4)) { Return (Zero) }
            Local0 = XVWD (Arg0 + PRST, Ones)
            // CLD_EXITED with the exit code, or CLD_KILLED with the signal.
            If (Local0 & 0x7F) { Return (2 | ((Local0 & 0x7F) << 8)) }
            Return (One | (Local0 & 0xFF00))
        }
        Local0 = XVWD (Arg0 + PRJS, Ones)
        If (Arg1 & 2)
        {
            If (Local0 & JCRS) { Return (5 | (Local0 & 0xFF00)) } // CLD_STOPPED
        }
        If (Arg1 & 8)
        {
            If (Local0 & JCRC) { Return (6 | (18 << 8)) } // CLD_CONTINUED, SIGCONT
        }
        Return (Zero)
    }

    // Consume the event WIEV reported: reap a zombie, or clear the report.
    Method (WICN, 1, NotSerialized)
    {
        If (!XVWD (Arg0 + PRTK, Ones))
        {
            PRDL (Arg0)
            Return ()
        }
        XSTQ (Arg0 + PRJS, XVWD (Arg0 + PRJS, Ones) & ~(JCRS | JCRC))
    }

    Name (WSIF, Buffer (128) {}) // Linux siginfo_t for waitid

    Method (WSCL, 0, NotSerialized)
    {
        Local0 = Zero
        While (Local0 < SizeOf (WSIF))
        {
            XSTQ (XADR (WSIF) + Local0, Zero)
            Local0 += 8
        }
    }

    // waitid (idtype, id, infop, options, rusage). WNOWAIT leaves the event
    // to be waited for again; Firefox's process watcher peeks that way
    // before reaping. Returns Ones when the caller must block.
    Method (SYWI, 2, NotSerialized)
    {
        Local0 = XVWD (Arg1 + 8 * 8, Ones) & 0xFFFFFFFF // idtype
        Local1 = XVWD (Arg1 + 9 * 8, Ones) & 0xFFFFFFFF // id
        Local6 = XVWD (Arg1 + 12 * 8, Ones) // infop
        Local7 = XVWD (Arg1 + 5 * 8, Ones) & 0xFFFFFFFF // options
        // WNOHANG, WSTOPPED, WEXITED, WCONTINUED, WNOWAIT, __WNOTHREAD/__WALL/__WCLONE
        If (Local7 & ~0xE100000F) { Return (Zero - 22) }
        If (!(Local7 & 0xE)) { Return (Zero - 22) }
        If (Local0 > 2) { Return (Zero - 22) } // P_PIDFD: no pidfds
        If (Local0 == One && !Local1) { Return (Zero - 22) }
        Local2 = XVWD (Arg0 + TSPR, Ones)
        If (Local0 == 2 && !Local1) { Local1 = XVWD (Local2 + PRPG, Ones) } // The caller's group
        If (Local6)
        {
            If (!URNG (Arg0, Local6, SizeOf (WSIF), WRIT)) { Return (Zero - 14) }
        }
        Local3 = PRHD
        Local4 = Zero
        While (Local3)
        {
            If (XVWD (Local3 + PRPA, Ones) == Local2 && WIDM (Local3, Local0, Local1))
            {
                Local4 = One
                Local5 = WIEV (Local3, Local7)
                If (Local5)
                {
                    WSCL ()
                    EXLE (XADR (WSIF), Zero, 17, 4) // SIGCHLD
                    EXLE (XADR (WSIF), 8, Local5 & 0xFF, 4)
                    EXLE (XADR (WSIF), 16, XVWD (Local3 + PRID, Ones), 4)
                    EXLE (XADR (WSIF), 24, (Local5 >> 8) & 0xFF, 4)
                    If (Local6)
                    {
                        If (!UCOP (Arg0, Local6, XADR (WSIF), SizeOf (WSIF))) { Return (Zero - 14) }
                    }
                    Local5 = XVWD (Arg1 + 7 * 8, Ones) // rusage
                    If (Local5)
                    {
                        If (!UCOP (Arg0, Local5, XADR (WRUS), SizeOf (WRUS))) { Return (Zero - 14) }
                    }
                    If (!(Local7 & 0x01000000)) { WICN (Local3) }
                    Return (Zero)
                }
            }
            Local3 = XVWD (Local3, Ones)
        }
        If (!Local4) { Return (Zero - 10) } // ECHILD
        If (Local7 & One)
        {
            // WNOHANG with nothing to report: si_pid 0.
            WSCL ()
            If (Local6)
            {
                If (!UCOP (Arg0, Local6, XADR (WSIF), SizeOf (WSIF))) { Return (Zero - 14) }
            }
            Return (Zero)
        }
        Return (Ones)
    }

    Name (TGLX, 0x200000000) // The leader exited; its record holds shared state.
    Name (TGSX, 0x100000000) // The group is exiting with the status in bits 0-15.

    // Shared process state (address-space ranges, descriptors, cwd, umask
    // and signal actions) lives in the thread group leader's record.
    Method (TGRL, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSGL, Ones)
        If (Local0) { Return (Local0) }
        Return (Arg0)
    }

    // Return One when the group has a live member other than Arg0.
    Method (TGOT, 1, NotSerialized)
    {
        Local0 = TGRL (Arg0)
        If (Local0 != Arg0 && !(XVWD (Local0 + TSGX, Ones) & TGLX)) { Return (One) }
        Local1 = XVWD (Local0 + TSTN, Ones)
        While (Local1)
        {
            If (Local1 != Arg0) { Return (One) }
            Local1 = XVWD (Local1 + TSTN, Ones)
        }
        Return (Zero)
    }

    // A live member of the group led by Arg0 for process-directed signals.
    Method (TGLV, 1, NotSerialized)
    {
        // LOr evaluates both operands, so test Arg0 before reading through it.
        If (!Arg0) { Return (Zero) }
        If (!(XVWD (Arg0 + TSGX, Ones) & TGLX)) { Return (Arg0) }
        Return (XVWD (Arg0 + TSTN, Ones))
    }

    // Make a task exit at its next dispatch, waking it if it is blocked.
    Method (TKIL, 1, NotSerialized)
    {
        XSTQ (Arg0 + TSKX, One)
        If (XVWD (Arg0 + TSST, Ones))
        {
            XSTQ (Arg0 + TSST, Zero)
            SQAP (Arg0)
            Return ()
        }
        SGWK (Arg0)
    }

    // Job control: process groups, sessions, stop and continue.
    // A stop is per process. The thread that takes a stop signal parks
    // (TSST) and marks the record stopped; the other threads park at their
    // next dispatch. A parked task is on no queue; JCCN requeues it.

    // The process record with PID Arg0, including zombies, or Zero.
    Method (JCFP, 1, NotSerialized)
    {
        If (!Arg0 || Arg0 > 0x7FFFFFFF) { Return (Zero) }
        Local0 = PRHD
        While (Local0)
        {
            If (XVWD (Local0 + PRID, Ones) == Arg0) { Return (Local0) }
            Local0 = XVWD (Local0, Ones)
        }
        Return (Zero)
    }

    // Whether process group Arg0 exists, in session Arg1 unless it is Ones.
    Method (JCPX, 2, NotSerialized)
    {
        Local0 = PRHD
        While (Local0)
        {
            If (XVWD (Local0 + PRPG, Ones) == Arg0)
            {
                If (Arg1 == Ones) { Return (One) }
                If (XVWD (Local0 + PRSI, Ones) == Arg1) { Return (One) }
            }
            Local0 = XVWD (Local0, Ones)
        }
        Return (Zero)
    }

    // POSIX orphaned process group: no live member has a parent in another
    // group of session Arg1.
    Method (JCOR, 2, NotSerialized)
    {
        Local0 = PRHD
        While (Local0)
        {
            If (XVWD (Local0 + PRPG, Ones) == Arg0 && XVWD (Local0 + PRTK, Ones))
            {
                Local1 = XVWD (Local0 + PRPA, Ones)
                If (Local1)
                {
                    If (XVWD (Local1 + PRPG, Ones) != Arg0 && XVWD (Local1 + PRSI, Ones) == Arg1)
                    {
                        Return (Zero)
                    }
                }
            }
            Local0 = XVWD (Local0, Ones)
        }
        Return (One)
    }

    // getpgid (Arg1) or, with Arg2, getsid (Arg1); PID zero is the caller.
    Method (JCGG, 3, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSPR, Ones)
        If (Arg1) { Local0 = JCFP (Arg1) }
        If (!Local0) { Return (Zero - 3) } // ESRCH
        If (Arg2) { Return (XVWD (Local0 + PRSI, Ones)) }
        Return (XVWD (Local0 + PRPG, Ones))
    }

    // setsid: fails for a process group leader.
    Method (JCSS, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSPR, Ones)
        Local1 = XVWD (Local0 + PRID, Ones)
        If (JCPX (Local1, Ones)) { Return (Zero - One) } // EPERM
        XSTQ (Local0 + PRPG, Local1)
        XSTQ (Local0 + PRSI, Local1)
        Return (Local1)
    }

    // setpgid (Arg1, Arg2) for the caller or one of its children.
    Method (JCSG, 3, NotSerialized)
    {
        If (Arg1 > 0x7FFFFFFF || Arg2 > 0x7FFFFFFF) { Return (Zero - 22) }
        Local0 = XVWD (Arg0 + TSPR, Ones)
        Local1 = Local0
        If (Arg1 && Arg1 != XVWD (Local0 + PRID, Ones))
        {
            Local1 = JCFP (Arg1)
            If (!Local1) { Return (Zero - 3) }
            If (XVWD (Local1 + PRPA, Ones) != Local0) { Return (Zero - 3) }
            If (XVWD (Local1 + PRSI, Ones) != XVWD (Local0 + PRSI, Ones)) { Return (Zero - One) }
        }
        Local2 = XVWD (Local1 + PRID, Ones)
        If (!Arg2) { Arg2 = Local2 }
        If (XVWD (Local1 + PRSI, Ones) == Local2) { Return (Zero - One) } // A session leader
        If (Arg2 != Local2)
        {
            If (!JCPX (Arg2, XVWD (Local0 + PRSI, Ones))) { Return (Zero - One) }
        }
        XSTQ (Local1 + PRPG, Arg2)
        Return (Zero)
    }

    // Send signal Arg2 to process record Arg1 with siginfo Arg3 and Arg4 (see
    // SGQI). Arg0 is the sending task, which is not woken, or Zero.
    Method (SGPR, 5, NotSerialized)
    {
        Local0 = TGLV (XVWD (Arg1 + PRTK, Ones))
        If (!Local0 || !Arg2) { Return () }
        SGQI (Local0, Arg2, Arg3, Arg4)
        If (Local0 != Arg0 && SGPN (Local0)) { SGWK (Local0) }
    }

    // Send a signal to every live process of group Arg1; ESRCH if none.
    Method (SGPG, 5, NotSerialized)
    {
        Local0 = PRHD
        Local1 = Zero
        While (Local0)
        {
            If (XVWD (Local0 + PRPG, Ones) == Arg1 && XVWD (Local0 + PRTK, Ones))
            {
                Local1 = One
                SGPR (Arg0, Local0, Arg2, Arg3, Arg4)
            }
            Local0 = XVWD (Local0, Ones)
        }
        If (!Local1) { Return (Zero - 3) }
        Return (Zero)
    }

    // Tell the parent of process record Arg0 that it stopped or continued:
    // SIGCHLD with CLD_* code Arg1 and status Arg2 unless the parent set
    // SA_NOCLDSTOP, and a recheck of a wait the parent is blocked in.
    Method (JCNT, 3, NotSerialized)
    {
        Local1 = XVWD (Arg0 + PRPA, Ones)
        If (!Local1) { Return () }
        Local2 = XVWD (Local1 + PRTK, Ones)
        If (!Local2) { Return () }
        Local3 = TGLV (Local2)
        If (!(XVWD (Local2 + TSAC + 16 * 32 + 8, Ones) & One) && Local3)
        {
            SGQI (Local3, 17, Arg1 | (Arg2 << 32), XVWD (Arg0 + PRID, Ones) & 0xFFFFFFFF)
        }
        Local5 = XVWD (Local1 + PRWT, Ones)
        If (!Local5)
        {
            If (Local3)
            {
                If (SGPN (Local3)) { SGWK (Local3) }
            }
            Return ()
        }
        Local3 = XVWD (Local5 + TSFR, Ones)
        Local4 = SYWT (Local5, Local3)
        If (Local4 != Ones)
        {
            XSTQ (Local1 + PRWT, Zero)
            XSTQ (Local3 + 14 * 8, Local4)
            SQAP (Local5)
        }
        ElseIf (SGPN (Local5)) { SGWK (Local5) }
    }

    // Task Arg0 took stop signal Arg1: park it and stop its process.
    Method (JCSP, 2, NotSerialized)
    {
        XSTQ (Arg0 + TSST, One)
        Local0 = XVWD (Arg0 + TSPR, Ones)
        If (XVWD (Local0 + PRJS, Ones) & JCSB) { Return () }
        XSTQ (Local0 + PRJS, JCSB | JCRS | (Arg1 << 8))
        JCNT (Local0, 5, Arg1) // CLD_STOPPED
    }

    // At dispatch: park task Arg0 if its process is stopped. SIGKILL and
    // a pending exit still run.
    Method (JCPK, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSPR, Ones)
        If (!Local0) { Return (Zero) }
        If (!(XVWD (Local0 + PRJS, Ones) & JCSB)) { Return (Zero) }
        If (XVWD (Arg0 + TSPE, Ones) & 0x100) { Return (Zero) }
        XSTQ (Arg0 + TSST, One)
        Return (One)
    }

    // SIGCONT or SIGKILL was sent to process record Arg0: discard its
    // pending stop signals and, if it is stopped, requeue its parked tasks.
    Method (JCCN, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + PRTK, Ones)
        If (!Local0) { Return () }
        Local1 = Local0
        While (Local1)
        {
            XSTQ (Local1 + TSPE, XVWD (Local1 + TSPE, Ones) & ~JCSM)
            If (XVWD (Local1 + TSST, Ones))
            {
                XSTQ (Local1 + TSST, Zero)
                SQAP (Local1)
            }
            Local1 = XVWD (Local1 + TSTN, Ones)
        }
        If (!(XVWD (Arg0 + PRJS, Ones) & JCSB)) { Return () }
        XSTQ (Arg0 + PRJS, JCRC)
        JCNT (Arg0, 6, 18) // CLD_CONTINUED, SIGCONT
    }

    // Make every other live member of Arg0's group exit.
    Method (TGKL, 1, NotSerialized)
    {
        Local0 = TGRL (Arg0)
        If (Local0 != Arg0 && !(XVWD (Local0 + TSGX, Ones) & TGLX)) { TKIL (Local0) }
        Local1 = XVWD (Local0 + TSTN, Ones)
        While (Local1)
        {
            If (Local1 != Arg0) { TKIL (Local1) }
            Local1 = XVWD (Local1 + TSTN, Ones)
        }
    }

    // Remove a non-leader thread from its group's list.
    Method (TUNL, 1, NotSerialized)
    {
        Local0 = TGRL (Arg0)
        While (Local0)
        {
            Local1 = XVWD (Local0 + TSTN, Ones)
            If (Local1 == Arg0)
            {
                XSTQ (Local0 + TSTN, XVWD (Arg0 + TSTN, Ones))
                Return (Zero)
            }
            Local0 = Local1
        }
        Return (Zero)
    }

    // CLONE_CHILD_CLEARTID: zero the thread's TID word and wake one joiner.
    Method (TCLR, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSCT, Ones)
        If (!Local0) { Return (Zero) }
        If (!UCOP (Arg0, Local0, XADR (EXZR), 4)) { Return (Zero) }
        Local1 = FXKY (Arg0, Local0)
        If (Local1) { FXWK (Local1, One) }
        Return (Zero)
    }

    // Exec from a thread whose leader already exited: take over the leader's
    // shared state and process record, then free the leader's record.
    Method (TADP, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSGL, Ones)
        XSTQ (Arg0 + TSUL, XVWD (Local0 + TSUL, Ones))
        XSTQ (Arg0 + TSFD, XVWD (Local0 + TSFD, Ones))
        XSTQ (Arg0 + TSSS, XVWD (Local0 + TSSS, Ones))
        XSTQ (Arg0 + TSMB, XVWD (Local0 + TSMB, Ones))
        XSTQ (Arg0 + TSCL, XVWD (Local0 + TSCL, Ones))
        XSTQ (Arg0 + TSWD, XVWD (Local0 + TSWD, Ones))
        XSTQ (Arg0 + TSUM, XVWD (Local0 + TSUM, Ones))
        XMOV (Arg0 + TSAC, Local0 + TSAC, 64 * 32)
        XSTQ (Arg0 + TSVP, XVWD (Local0 + TSVP, Ones))
        XSTQ (Arg0 + TSGL, Zero)
        XSTQ (Arg0 + TSTN, Zero)
        XSTQ (Arg0 + TSTD, Zero)
        XSTQ (XVWD (Arg0 + TSPR, Ones) + PRTK, Arg0)
        VUNM (Local0, TSIZ)
    }

    // Exit one task. Arg2 makes the whole thread group exit with status Arg1
    // (exit_group, fatal signals and faults). The process exits with its
    // last live member; an exiting leader keeps its record for the others.
    Method (PREX, 3, NotSerialized)
    {
        Local0 = TGRL (Arg0)
        Local1 = XVWD (Local0 + TSGX, Ones)
        If (Arg2 && !(Local1 & TGSX))
        {
            Local1 |= TGSX | (Arg1 & 0xFFFF)
            XSTQ (Local0 + TSGX, Local1)
        }
        If (Local1 & TGSX) { Arg1 = Local1 & 0xFFFF }
        If (Arg2) { TGKL (Arg0) }
        If (TGOT (Arg0))
        {
            TCLR (Arg0)
            If (Local0 == Arg0)
            {
                XSTQ (Arg0 + TSGX, XVWD (Arg0 + TSGX, Ones) | TGLX)
                Return (Zero)
            }
            TUNL (Arg0)
            VUNM (Arg0, TSIZ)
            Return (Zero)
        }
        If (Local0 != Arg0)
        {
            // The leader exited earlier; finish the process through its record.
            TUNL (Arg0)
            VUNM (Arg0, TSIZ)
        }
        Return (PRXX (Local0, Arg1))
    }

    Method (PRXX, 2, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSPR, Ones)
        Local1 = XVWD (Local0 + PRPA, Ones)
        RLRL (Zero, Local0)
        XSTQ (Local0 + PRTK, Zero)
        XSTQ (Local0 + PRST, Arg1)
        VFRE (Arg0)
        SDEL (Arg0)

        // Orphans continue running and are reaped automatically on exit.
        Local2 = PRHD
        While (Local2)
        {
            Local3 = XVWD (Local2, Ones)
            If (XVWD (Local2 + PRPA, Ones) == Local0)
            {
                XSTQ (Local2 + PRPA, Zero)
                If (!XVWD (Local2 + PRTK, Ones)) { PRDL (Local2) }
            }
            Local2 = Local3
        }
        If (!Local1)
        {
            PRDL (Local0)
        }
        Else
        {
            Local2 = XVWD (Local1 + PRTK, Ones)
            Local3 = Local2 + TSAC + 16 * 32 // SIGCHLD
            // CLD_EXITED with the exit code, or CLD_KILLED with the signal.
            Local6 = One | (((Arg1 >> 8) & 0xFF) << 32)
            If (Arg1 & 0x7F) { Local6 = 2 | ((Arg1 & 0x7F) << 32) }
            Local7 = XVWD (Local0 + PRID, Ones) & 0xFFFFFFFF
            If (XVWD (Local3, Ones) == One || (XVWD (Local3 + 8, Ones) & 2))
            {
                PRDL (Local0)
            }
            Local2 = TGLV (Local2)
            SGQI (Local2, 17, Local6, Local7)
            // PRWT names the parent's thread blocked in wait4.
            Local5 = XVWD (Local1 + PRWT, Ones)
            If (!Local5)
            {
                If (SGPN (Local2)) { SGWK (Local2) }
                Return (Zero)
            }
            Local3 = XVWD (Local5 + TSFR, Ones)
            Local4 = SYWT (Local5, Local3)
            If (Local4 != Ones)
            {
                XSTQ (Local1 + PRWT, Zero)
                XSTQ (Local3 + 14 * 8, Local4)
                SQAP (Local5)
            }
            ElseIf (SGPN (Local5)) { SGWK (Local5) }
        }
        Return (Zero)
    }

    // Copy a user pointer, including pointers straddling two pages.
    // A user pointer can never equal Ones, which signals a bad address.
    Method (URDQ, 2, NotSerialized)
    {
        If (Arg1 >= USTP - 7) { Return (Ones) }
        Local0 = Zero
        Local1 = Zero
        While (Local1 < 8)
        {
            Local2 = UPHY (Arg0, Arg1 + Local1, Zero)
            If (!Local2) { Return (Ones) }
            Local0 |= XBYT (Local2) << (Local1 * 8)
            Increment (Local1)
        }
        Return (Local0)
    }

    // Append one auxv pair at Arg0 and return the next slot.
    Method (UXAP, 3, NotSerialized)
    {
        XSTQ (Arg0, Arg1)
        XSTQ (Arg0 + 8, Arg2)
        Return (Arg0 + 16)
    }

    // Fill the System V auxiliary vector at Arg1 (up to 18 pairs, zeroed by the
    // caller so the last pair is AT_NULL). Arg2 is the user address of the
    // 16 AT_RANDOM bytes. AT_SYSINFO_EHDR is the vDSO ELLD just mapped.
    Method (UXAV, 3, NotSerialized)
    {
        Local0 = UXAP (Arg1, 6, PGSZ) // AT_PAGESZ
        Local0 = UXAP (Local0, 16, XCPD (One, 3)) // AT_HWCAP: CPUID.1 EDX
        Local0 = UXAP (Local0, 26, Zero) // AT_HWCAP2
        If (XVWD (Arg0 + TSPH, Ones))
        {
            Local0 = UXAP (Local0, 3, XVWD (Arg0 + TSPH, Ones)) // AT_PHDR
            Local0 = UXAP (Local0, 4, 56) // AT_PHENT
            Local0 = UXAP (Local0, 5, XVWD (Arg0 + TSPN, Ones)) // AT_PHNUM
        }
        Local0 = UXAP (Local0, 7, XVWD (Arg0 + TSIB, Ones)) // AT_BASE
        Local0 = UXAP (Local0, 8, Zero) // AT_FLAGS
        Local0 = UXAP (Local0, 9, XVWD (Arg0 + TSEN, Ones)) // AT_ENTRY
        // Every process runs as root; listing the IDs keeps libc out of
        // its secure (setuid) mode.
        Local0 = UXAP (Local0, 11, Zero) // AT_UID
        Local0 = UXAP (Local0, 12, Zero) // AT_EUID
        Local0 = UXAP (Local0, 13, Zero) // AT_GID
        Local0 = UXAP (Local0, 14, Zero) // AT_EGID
        Local0 = UXAP (Local0, 17, 100) // AT_CLKTCK
        Local0 = UXAP (Local0, 23, Zero) // AT_SECURE
        If (VDEX) { Local0 = UXAP (Local0, 33, VDEX) } // AT_SYSINFO_EHDR
        UXAP (Local0, 25, Arg2) // AT_RANDOM
    }

    // Fill 16 bytes at Arg0 for AT_RANDOM, from RDRAND when present.
    Method (UXRN, 1, NotSerialized)
    {
        Local0 = Zero
        While (Local0 < 16)
        {
            Local1 = Zero
            // AML || does not short-circuit: test for RDRAND first.
            If (XCPD (One, 2) & 0x40000000) { Local1 = XRNG (Arg0 + Local0) }
            If (!Local1)
            {
                XSTQ (Arg0 + Local0, (XTSC () ^ (Arg0 << 7) ^ Local0) * 0x9E3779B97F4A7C15)
            }
            Local0 += 8
        }
    }

    // Exec argument copies cache the last translated page of the source
    // (calling) and destination (new) address spaces.
    Name (EXCV, Ones)
    Name (EXCH, Zero)
    Name (EXDV, Ones)
    Name (EXDA, Zero)
    Name (EXAM, 0x100000) // ARG_MAX: string bytes plus pointers, 1/4 of USSZ
    Name (EXNP, Zero) // Pointers counted by EXAC
    Name (EXNB, Zero) // String bytes counted by EXAC
    Name (EXPP, Zero) // Next argv/envp slot in the new stack
    Name (EXSS, Zero) // Next string byte in the new stack
    Name (EXRP, Zero) // Initial stack pointer chosen by EXST
    Name (EXRV, Zero) // End of the argv/envp slots reserved by EXST
    Name (EXAV, Buffer (288) {}) // 18 auxv pairs, the last AT_NULL
    Name (XRBF, Buffer (16) {}) // AT_RANDOM bytes
    Name (EXRA, Zero) // Their user address

    // Read one byte of the calling task's memory, or Ones for a bad address.
    Method (EXRB, 2, NotSerialized)
    {
        If (Arg1 >= USTP) { Return (Ones) }
        Local0 = Arg1 & ~(PGSZ - One)
        If (Local0 != EXCV)
        {
            Local1 = UPHY (Arg0, Local0, Zero)
            If (!Local1) { Return (Ones) }
            EXCH = Local1
            EXCV = Local0
        }
        Return (XBYT (EXCH + (Arg1 & (PGSZ - One))))
    }

    // Translate a new-stack address, faulting in its sparse stack page.
    Method (EXDQ, 2, NotSerialized)
    {
        Local0 = Arg1 & ~(PGSZ - One)
        If (Local0 != EXDV)
        {
            Local1 = UPHY (Arg0, Local0, WRIT)
            If (!Local1) { Return (Zero) }
            EXDA = Local1
            EXDV = Local0
        }
        Return (EXDA + (Arg1 & (PGSZ - One)))
    }

    Method (EXPB, 3, NotSerialized)
    {
        Local0 = EXDQ (Arg0, Arg1)
        If (!Local0) { Return (Zero) }
        XSTB (Local0, Arg2)
        Return (One)
    }

    // Arg1 is 8-byte aligned, so the quadword stays within one page.
    Method (EXPQ, 3, NotSerialized)
    {
        Local0 = EXDQ (Arg0, Arg1)
        If (!Local0) { Return (Zero) }
        XSTQ (Local0, Arg2)
        Return (One)
    }

    // Count the pointers and string bytes of a user vector into EXNP and EXNB.
    Method (EXAC, 2, NotSerialized)
    {
        If (!Arg1) { Return (Zero) }
        While (One)
        {
            Local0 = URDQ (Arg0, Arg1)
            If (Local0 >= USTP) { Return (Zero - 14) } // EFAULT
            If (!Local0) { Break }
            Arg1 += 8
            Increment (EXNP)
            While (One)
            {
                Local1 = EXRB (Arg0, Local0)
                If (Local1 == Ones) { Return (Zero - 14) }
                Increment (EXNB)
                Increment (Local0)
                If (!Local1) { Break }
            }
            If (EXNB + EXNP * 8 > EXAM) { Return (Zero - 7) } // E2BIG
        }
        Return (Zero)
    }

    // Copy a user vector's strings to EXSS and their addresses to EXPP.
    // The strings were counted already, so they must still fit below USTP.
    Method (EXAW, 3, NotSerialized)
    {
        If (!Arg2) { Return (Zero) }
        While (One)
        {
            Local0 = URDQ (Arg0, Arg2)
            If (Local0 >= USTP) { Return (Zero - 14) }
            If (!Local0) { Break }
            Arg2 += 8
            If (EXPP + 8 > EXRV) { Return (Zero - 7) }
            If (!EXPQ (Arg1, EXPP, EXSS)) { Return (Zero - 12) }
            EXPP += 8
            While (One)
            {
                Local1 = EXRB (Arg0, Local0)
                If (Local1 == Ones) { Return (Zero - 14) }
                If (EXSS >= USTP) { Return (Zero - 7) }
                If (!EXPB (Arg1, EXSS, Local1)) { Return (Zero - 12) }
                Increment (EXSS)
                Increment (Local0)
                If (!Local1) { Break }
            }
        }
        Return (Zero)
    }

    // Copy argv and envp onto the new task's stack in the System V layout:
    // EXRP points at argc, then argv, NULL, envp, NULL and auxv; the strings
    // follow up to USTP. Sparse stack pages are faulted in as needed, up to
    // EXAM bytes. Arg4 strings from SBBF replace argv[0] for an interpreted
    // script.
    Method (EXST, 5, NotSerialized)
    {
        EXCV = Ones
        EXDV = Ones
        EXNP = Arg4
        EXNB = Zero
        Local5 = XADR (SBBF)
        Local2 = Arg4
        While (Local2)
        {
            Local7 = XBYT (Local5)
            Increment (EXNB)
            Increment (Local5)
            If (!Local7) { Decrement (Local2) }
        }
        If (Arg4 && Arg2)
        {
            Local5 = URDQ (Arg0, Arg2)
            If (Local5 >= USTP) { Return (Zero - 14) }
            If (Local5) { Arg2 += 8 }
        }
        Local0 = EXAC (Arg0, Arg2)
        If (Local0) { Return (Local0) }
        Local3 = EXNP // argc
        Local0 = EXAC (Arg0, Arg3)
        If (Local0) { Return (Local0) }

        Local1 = USTP - EXNB // Strings
        EXRA = (Local1 - 16) & ~15 // AT_RANDOM bytes
        Local4 = (EXRA - (8 + (EXNP + 2) * 8 + SizeOf (EXAV))) & ~15
        EXRP = Local4
        EXRV = Local4 + 8 + (EXNP + 1) * 8 // envp terminator
        EXPP = Local4 + 8
        EXSS = Local1
        If (!EXPQ (Arg1, Local4, Local3)) { Return (Zero - 12) }

        Local5 = XADR (SBBF)
        Local2 = Arg4
        While (Local2)
        {
            If (!EXPQ (Arg1, EXPP, EXSS)) { Return (Zero - 12) }
            EXPP += 8
            While (One)
            {
                Local7 = XBYT (Local5)
                If (!EXPB (Arg1, EXSS, Local7)) { Return (Zero - 12) }
                Increment (EXSS)
                Increment (Local5)
                If (!Local7) { Break }
            }
            Decrement (Local2)
        }
        Local0 = EXAW (Arg0, Arg1, Arg2)
        If (Local0) { Return (Local0) }
        If (EXPP != Local4 + 8 + Local3 * 8) { Return (Zero - 7) }
        If (!EXPQ (Arg1, EXPP, Zero)) { Return (Zero - 12) }
        EXPP += 8
        Local0 = EXAW (Arg0, Arg1, Arg3)
        If (Local0) { Return (Local0) }
        If (!EXPQ (Arg1, EXPP, Zero)) { Return (Zero - 12) }
        EXPP += 8

        UXRN (XADR (XRBF))
        If (!EXPQ (Arg1, EXRA, XVWD (XADR (XRBF), Ones))) { Return (Zero - 12) }
        If (!EXPQ (Arg1, EXRA + 8, XVWD (XADR (XRBF) + 8, Ones))) { Return (Zero - 12) }
        XMOV (XADR (EXAV), XADR (EXZR), SizeOf (EXAV))
        UXAV (Arg1, XADR (EXAV), EXRA)
        Local2 = Zero
        While (Local2 < SizeOf (EXAV))
        {
            Local0 = XVWD (XADR (EXAV) + Local2, Ones)
            If (!EXPQ (Arg1, EXPP + Local2, Local0)) { Return (Zero - 12) }
            Local2 += 8
        }
        Return (Zero)
    }

    // Keep process diagnostics off the graphical console.
    Method (SPNM, 2, NotSerialized)
    {
        Local0 = Zero
        While (Local0 < SizeOf (Arg0))
        {
            SPUT (DerefOf (Index (Arg0, Local0)))
            Increment (Local0)
        }
        Local0 = 64
        While (Local0)
        {
            Local0 -= 4
            SPUT (DerefOf (Index (HEXD, (Arg1 >> Local0) & 0xF)))
        }
        Return (Zero)
    }

    // Fork and exec run under the scheduler lock. With PLTE One, log stalls
    // of 50 ms or more, using the same monotonic clock as Xvfb.
    Name (PLTE, Zero)
    Method (PLAT, 3, NotSerialized)
    {
        If (!PLTE) { Return (Zero) }
        Local0 = MNOW ()
        If (!Arg2 || Local0 - Arg2 < 50000000) { Return (Zero) }
        SPNM ("AMLPROC syscall=0x", Arg1)
        SPNM (" pid=0x", XVWD (XVWD (Arg0 + TSPR, Ones) + PRID, Ones))
        SPNM (" end_us=0x", Local0 / 1000)
        SPNM (" lock_us=0x", (Local0 - Arg2) / 1000)
        SPUT (0x0D)
        SPUT (0x0A)
        Return (Zero)
    }

    // Diagnostic syscall profile: aggregate cycles while handling each syscall
    // under the scheduler lock, plus page faults and lock wait after user code.
    // KPDM prints only the eight most expensive syscall numbers per interval.
    // Set KPRF to One to enable it; the dump stalls every CPU while it writes
    // to COM1, so leave it off for interactive use.
    Name (KPRF, One) // TEMP measurement
    Name (KPSB, Buffer (512 * 16) {})
    Name (KPFN, Zero)
    Name (KPFC, Zero)
    Name (KPLN, Zero)
    Name (KPLW, Zero)
    Name (KPNX, Zero)
    Name (KPST, Zero)

    // TEMP per-thread profile: tid, user, kernel and lock wait cycles.
    Name (KPTT, Buffer (512 * 32) {})
    Method (KPTH, 3, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSTD, Ones)
        If (!Local0)
        {
            Local1 = XVWD (Arg0 + TSPR, Ones)
            If (Local1) { Local0 = XVWD (Local1 + PRID, Ones) }
        }
        Local2 = XADR (KPTT) + (Local0 & 0x1FF) * 32
        XSTQ (Local2, Local0)
        XSTQ (Local2 + Arg1, XVWD (Local2 + Arg1, Ones) + Arg2)
    }

    Method (KPSY, 2, NotSerialized)
    {
        Local0 = XADR (KPSB) + (Arg0 & 0x1FF) * 16
        XSTQ (Local0, XVWD (Local0, Ones) + One)
        XSTQ (Local0 + 8, XVWD (Local0 + 8, Ones) + Arg1)
    }

    // TEMP: split mmap cost by kind (slot 0x1F0 | anon 1 | fixed 2 | >1 MiB 4 | error 8).
    Method (KPMM, 2, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSFR, Ones)
        Local1 = 0x1F0
        If (XVWD (Local0 + 5 * 8, Ones) & 0x20) { Local1 |= One }
        If (XVWD (Local0 + 5 * 8, Ones) & 0x100010) { Local1 |= 2 }
        If (XVWD (Local0 + 9 * 8, Ones) > 0x100000) { Local1 |= 4 }
        If (XVWD (Local0 + 14 * 8, Ones) >> 63) { Local1 |= 8 }
        KPSY (Local1, Arg1)
        If (Local1 == 0x1F4)
        {
            Increment (KPMC)
            If (KPMC & 0xFF) { Return (Zero) }
            Local2 = UFDL (Arg0, XVWD (Local0 + 7 * 8, Ones) & 0xFFFFFFFF)
            Local3 = Zero
            If (Local2) { Local3 = XVWD (Local2, Ones) }
            Local4 = XVWD (Arg0 + TSPR, Ones)
            Local5 = Zero
            While (Local5 < 16)
            {
                Local6 = XBYT (Local4 + PRNM + Local5)
                If (!Local6) { Break }
                SPUT (Local6)
                Increment (Local5)
            }
            SPNM (" KPMM len=0x", XVWD (Local0 + 9 * 8, Ones))
            SPNM (" off=0x", XVWD (Local0 + 6 * 8, Ones))
            SPNM (" prot=0x", XVWD (Local0 + 12 * 8, Ones))
            SPNM (" flags=0x", XVWD (Local0 + 5 * 8, Ones))
            If (Local3)
            {
                SPNM (" size=0x", XVWD (Local3 + VNSZ, Ones))
                SPNM (" ino=0x", XVWD (Local3 + VNIN, Ones))
            }
            SPNM (" us=0x", Arg1 / CTMH)
            SPNM (" pid=0x", XVWD (Local4 + PRID, Ones))
            SPNM (" rip=0x", XVWD (Local0 + 15 * 8, Ones))
            SPNM (" hint=0x", XVWD (Local0 + 8 * 8, Ones))
            SPNM (" ret=0x", XVWD (Local0 + 14 * 8, Ones))
            SPNM (" ufnd_us=0x", KPA1 / CTMH)
            SPNM (" ummp_us=0x", KPA2 / CTMH)
            SPUT (0x0D)
            SPUT (0x0A)
        }
    }
    Name (KPMC, Zero)

    Method (KPDM, 0, NotSerialized)
    {
        Local0 = MNOW ()
        If (!CTMH || !Local0) { Return (Zero) }
        If (!KPNX)
        {
            KPNX = Local0 + 2000000000 // TEMP 2 s
            KPST = Local0
            Return (Zero)
        }
        If (Local0 < KPNX) { Return (Zero) }
        SPNM ("KPROF wall_us=0x", (Local0 - KPST) / 1000)
        SPNM (" faults=0x", KPFN)
        SPNM (" fault_us=0x", KPFC / CTMH)
        SPNM (" lockwaits=0x", KPLN)
        SPNM (" lockwait_us=0x", KPLW / CTMH)
        SPNM (" held_us=0x", XLKP (0x100) / CTMH)
        SPNM (" acquires=0x", XLKP (0x101))
        SPNM (" spin_us=0x", XLKP (0x102) / CTMH)
        SPNM (" maxhold_us=0x", XLKP (0x103) / CTMH)
        SPNM (" cr3_us=0x", XLKP (0x104) / CTMH)
        SPNM (" gc_skips=0x", XLKP (0x105))
        SPNM (" sub_spin_us=0x", XLKP (0x106) / CTMH)
        SPNM (" order_errs=0x", XLKP (0x107))
        SPNM (" fast_faults=0x", XLKP (0x108))
        SPNM (" fast_syscalls=0x", XLKP (0x109))
        SPUT (0x0D)
        SPUT (0x0A)
        SPNM ("KPROF epoll ready=0x", EPIM)
        SPNM (" empty=0x", EPZT)
        SPNM (" blocked=0x", EPBL)
        SPNM (" et_held=0x", EPET)
        SPNM (" last_tid=0x", EPLT)
        SPNM (" last_events=0x", EPLM)
        SPNM (" rechecks=0x", PWSC)
        SPNM (" skipped=0x", PWSK)
        SPNM (" sknt=0x", SKNP)
        SPNM (" sknt_us=0x", SKNC / CTMH)
        SPUT (0x0D)
        SPUT (0x0A)
        EPIM = Zero
        EPZT = Zero
        EPBL = Zero
        EPET = Zero
        PWSC = Zero
        PWSK = Zero
        SKNP = Zero
        SKNC = Zero
        Local1 = Zero
        While (Local1 < 16) // TEMP 16
        {
            Local2 = Zero // Scan for the largest accumulated syscall cost.
            Local3 = Zero
            Local4 = Zero
            While (Local2 < 512)
            {
                Local5 = XADR (KPSB) + Local2 * 16
                Local6 = XVWD (Local5 + 8, Ones)
                If (Local6 > Local3)
                {
                    Local3 = Local6
                    Local4 = Local2
                }
                Increment (Local2)
            }
            If (!Local3) { Break }
            Local5 = XADR (KPSB) + Local4 * 16
            SPNM ("KPROF sys=0x", Local4)
            SPNM (" n=0x", XVWD (Local5, Ones))
            SPNM (" us=0x", Local3 / CTMH)
            SPUT (0x0D)
            SPUT (0x0A)
            XSTQ (Local5, Zero)
            XSTQ (Local5 + 8, Zero)
            Increment (Local1)
        }
        Local1 = Zero
        While (Local1 < 512)
        {
            Local2 = XADR (KPSB) + Local1 * 16
            XSTQ (Local2, Zero)
            XSTQ (Local2 + 8, Zero)
            Increment (Local1)
        }
        Local1 = Zero
        While (Local1 < 512)
        {
            Local2 = XADR (KPTT) + Local1 * 32
            Local3 = XVWD (Local2 + 8, Ones) + XVWD (Local2 + 16, Ones) + XVWD (Local2 + 24, Ones)
            If (Local3 / CTMH > 1000000)
            {
                SPNM ("KPROF tid=0x", XVWD (Local2, Ones))
                SPNM (" user=0x", XVWD (Local2 + 8, Ones) / CTMH)
                SPNM (" kern=0x", XVWD (Local2 + 16, Ones) / CTMH)
                SPNM (" wait=0x", XVWD (Local2 + 24, Ones) / CTMH)
                SPUT (0x0D)
                SPUT (0x0A)
            }
            XSTQ (Local2 + 8, Zero)
            XSTQ (Local2 + 16, Zero)
            XSTQ (Local2 + 24, Zero)
            Increment (Local1)
        }
        KPFN = Zero
        KPFC = Zero
        KPLN = Zero
        KPLW = Zero
        KPST = Local0
        KPNX = Local0 + 2000000000 // TEMP 2 s
        Return (Zero)
    }

    // "#!" scripts: the first line names an ELF interpreter and at most one
    // argument. SBBF receives "interp\0[arg\0]script\0" for EXST to place
    // ahead of argv[1..]; SBCT counts those strings.
    Name (SBBF, Buffer (1536) {})
    Name (SBCT, Zero)
    Name (SBIV, Zero)

    Method (SBOK, 1, NotSerialized)
    {
        If (XVWD (Arg0 + VNTY, Ones) != 8) { Return (Zero) }
        If (XVWD (Arg0 + VNSZ, Ones) < 3) { Return (Zero) }
        If (VENS (Arg0, Zero, 2, Zero)) { Return (Zero) }
        Return (ELWD (XVWD (Arg0 + VNDA, Ones), Zero, 2) == 0x2123)
    }

    Method (SBPR, 3, NotSerialized)
    {
        If (XVWD (Arg1 + VNTY, Ones) != 8) { Return (Zero - 13) } // EACCES
        If (!SBOK (Arg1)) { Return (Zero - 8) } // ENOEXEC
        Local1 = XVWD (Arg1 + VNSZ, Ones)
        If (Local1 > 256) { Local1 = 256 }
        If (VENS (Arg1, Zero, Local1, Zero)) { Return (Zero - 5) }
        Local0 = XVWD (Arg1 + VNDA, Ones)
        Local2 = 2
        While (Local2 < Local1)
        {
            Local3 = XBYT (Local0 + Local2)
            If (Local3 != 0x20 && Local3 != 9) { Break }
            Increment (Local2)
        }
        Local4 = XADR (SBBF)
        Local5 = Zero
        While (Local2 < Local1)
        {
            Local3 = XBYT (Local0 + Local2)
            If (Local3 == 0x20 || Local3 == 9 || Local3 == 0x0A || !Local3) { Break }
            XSTB (Local4 + Local5, Local3)
            Increment (Local2)
            Increment (Local5)
        }
        If (!Local5) { Return (Zero - 8) }
        Local6 = Local5
        XSTB (Local4 + Local5, Zero)
        Increment (Local5)
        SBCT = One
        While (Local2 < Local1)
        {
            Local3 = XBYT (Local0 + Local2)
            If (Local3 != 0x20 && Local3 != 9) { Break }
            Increment (Local2)
        }
        Local7 = Local5
        While (Local2 < Local1)
        {
            Local3 = XBYT (Local0 + Local2)
            If (Local3 == 0x0A || !Local3) { Break }
            XSTB (Local4 + Local5, Local3)
            Increment (Local2)
            Increment (Local5)
        }
        While (Local5 > Local7)
        {
            Local3 = XBYT (Local4 + Local5 - One)
            If (Local3 != 0x20 && Local3 != 9 && Local3 != 0x0D) { Break }
            Decrement (Local5)
        }
        If (Local5 > Local7)
        {
            XSTB (Local4 + Local5, Zero)
            Increment (Local5)
            SBCT = 2
        }
        Local3 = VROT
        If (XBYT (Local4) != 0x2F) { Local3 = VCWD (Arg0) }
        Local3 = VWAT (Local3, Local4, Local6, Arg0, Zero)
        If (Local3 >= Zero - 4095) { Return (Local3) }
        If (!VFEX (Local3)) { Return (Zero - 8) } // Nested interpreters are unsupported
        SBIV = Local3
        Local6 = Zero
        While (One)
        {
            If (Local5 >= SizeOf (SBBF)) { Return (Zero - 36) }
            If (Arg2 + Local6 >= USTP) { Return (Zero - 14) }
            Local7 = UPHY (Arg0, Arg2 + Local6, Zero)
            If (!Local7) { Return (Zero - 14) }
            Local7 = XBYT (Local7)
            XSTB (Local4 + Local5, Local7)
            Increment (Local5)
            Increment (Local6)
            If (!Local7) { Break }
        }
        Increment (SBCT)
        Return (Zero)
    }

    Method (SYEX, 4, NotSerialized)
    {
        Local0 = UENT (Arg0, Arg1, 0xFFFFFF9C)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        SBCT = Zero
        Local5 = Local0
        If (!VFEX (Local0))
        {
            Local5 = SBPR (Arg0, Local0, Arg1)
            If (Local5) { Return (Local5) }
            Local5 = SBIV
        }

        Local1 = STAL ()
        If (!Local1) { Return (Zero - 12) }
        Local2 = PALC ()
        If (!Local2)
        {
            SDEL (Local1)
            Return (Zero - 12)
        }
        XCLR (HHDO + Local2)
        XSTQ (Local1 + TSCR, Local2)
        Local3 = ELLD (Local1, Local5)
        Local4 = Zero - 8 // ENOEXEC
        If (ELER) { Local4 = ELER }
        If (Local3) { Local4 = EXST (Arg0, Local1, Arg2, Arg3, SBCT) }
        If (Local4)
        {
            SDEL (Local1)
            Return (Local4)
        }

        PCEX (XVWD (Arg0 + TSPR, Ones), Local1,
            XVWD (Local0 + VNNA, Ones), XVWD (Local0 + VNNL, Ones), EXRP)
        XSTQ (XVWD (Arg0 + TSPR, Ones) + PRXV, Local0)
        // Commit only after the image and arguments have been copied.
        VFRE (Arg0)
        // The temporary task takes ownership of the old address space.
        XSTQ (Local1 + TSCR, XVWD (Arg0 + TSCR, Ones))
        XSTQ (Arg0 + TSCR, Local2)
        XSTQ (Arg0 + TSKG, Zero)
        Local2 = XVWD (Local1 + TSUL, Ones)
        XSTQ (Local1 + TSUL, XVWD (TGRL (Arg0) + TSUL, Ones))
        XSTQ (TGRL (Arg0) + TSUL, Local2)
        XSTQ (Arg0 + TSSG, XVWD (Local1 + TSSG, Ones))
        SDEL (Local1)

        Local6 = Zero
        While (Local6 < FDLM)
        {
            Local5 = XVWD (FDCA (Arg0, Local6), Ones)
            If (Local5)
            {
                XSTQ (FDCA (Arg0, Local6), Zero)
                Local7 = Zero
                While (Local7 < 64)
                {
                    If (Local5 & (One << Local7)) { FDCL (FDSA (Arg0, Local6 + Local7)) }
                    Increment (Local7)
                }
            }
            Local6 += 64
        }
        Local5 = TGRL (Arg0) + TSAC
        While (Local5 < TGRL (Arg0) + TSAC + 64 * 32)
        {
            If (XVWD (Local5, Ones) != One)
            {
                XMOV (Local5, XADR (EXZR), 32)
            }
            Local5 += 32
        }
        XMOV (Arg0 + TSAS, XADR (EXZR), 24)
        XSTQ (Arg0 + TSMB, Zero)
        XSTQ (Arg0 + TSFS, Zero)
        XSTQ (Arg0 + TSGS, Zero)
        XCLR (Arg0 + TSFX)
        XSTQ (Arg0 + TSFX, 0x037F)
        XSTQ (Arg0 + TSFX + 24, 0x1F80)
        XMOV (Arg0 + TSIZ - 20 * 8, XADR (EXZR), 20 * 8)
        SFRM (Arg0, Local3, Zero, EXRP)
        XSTQ (Arg0 + TSSS, EXRP)
        Return (Zero)
    }

    Name (SLHD, Zero)
    Name (TSDL, 704) // Monotonic wake deadline in ns
    Name (TMVL, Buffer (16) {})

    Method (RCMR, 1, NotSerialized)
    {
        RTCI = Arg0
        Return (RTCD)
    }

    // Days since 1970-01-01 for a Gregorian date.
    Method (SYDT, 3, NotSerialized)
    {
        Local0 = Arg0 - One
        Local1 = (Arg0 - 1970) * 365 + Local0 / 4 - 492 -
            (Local0 / 100 - 19) + (Local0 / 400 - 4)
        Local2 = One
        While (Local2 < Arg1)
        {
            If (Local2 == 2)
            {
                Local1 += 28
                If (!(Arg0 % 4) && ((Arg0 % 100) || !(Arg0 % 400))) { Local1 += One }
            }
            ElseIf (Local2 == 4 || Local2 == 6 || Local2 == 9 || Local2 == 11)
            {
                Local1 += 30
            }
            Else { Local1 += 31 }
            Increment (Local2)
        }
        Return (Local1 + Arg2 - One)
    }

    // Read the CMOS clock as Unix seconds. Return Ones if the RTC is unavailable.
    Method (SYTM, 0, Serialized)
    {
        Local0 = Zero
        While (Local0 < 10000)
        {
            If (!(RCMR (0x0A) & 0x80)) { Break } // Wait for update-in-progress to clear.
            Increment (Local0)
        }
        If (Local0 == 10000 || !(RCMR (0x0D) & 0x80)) { Return (Ones) }

        Local0 = RCMR (0x0B) // Status B
        Local1 = RCMR (0x00) // Seconds
        Local2 = RCMR (0x02) // Minutes
        Local3 = RCMR (0x04) // Hours
        Local4 = RCMR (0x07) // Day
        Local5 = RCMR (0x08) // Month
        Local6 = RCMR (0x09) // Year within century
        Local7 = RCMR (0x32) // Century
        If (!(Local0 & 0x04)) // BCD mode
        {
            Local1 = (Local1 & 0x0F) + ((Local1 >> 4) * 10)
            Local2 = (Local2 & 0x0F) + ((Local2 >> 4) * 10)
            Local3 = (((Local3 & 0x7F) & 0x0F) + (((Local3 & 0x7F) >> 4) * 10)) | (Local3 & 0x80)
            Local4 = (Local4 & 0x0F) + ((Local4 >> 4) * 10)
            Local5 = (Local5 & 0x0F) + ((Local5 >> 4) * 10)
            Local6 = (Local6 & 0x0F) + ((Local6 >> 4) * 10)
            Local7 = (Local7 & 0x0F) + ((Local7 >> 4) * 10)
        }
        If (!(Local0 & 0x02)) // 12-hour mode
        {
            Local0 = Local3 & 0x80
            Local3 &= 0x7F
            If (Local3 == 12) { Local3 = Zero }
            If (Local0) { Local3 += 12 }
        }
        If (!Local7)
        {
            If (Local6 >= 70) { Local7 = 19 }
            Else { Local7 = 20 }
        }
        Local7 = Local7 * 100 + Local6
        If (Local7 < 1970 || Local7 > 9999 || Local5 < 1 || Local5 > 12 ||
            Local4 < 1 || Local4 > 31 || Local3 > 23 || Local2 > 59 || Local1 > 60)
        {
            Return (Ones)
        }
        Local1 = SYDT (Local7, Local5, Local4) * 86400 + Local3 * 3600 + Local2 * 60 + Local1
        Return (Local1)
    }

    // Wake elapsed nanosleeps. The scheduler owns this ordered list.
    Method (SWAK, 0, NotSerialized)
    {
        If (!SLHD) { Return () }
        Local1 = MNOW ()
        While (SLHD)
        {
            If (XVWD (SLHD + TSDL, Ones) > Local1) { Break }
            Local0 = SLHD
            SLHD = XVWD (Local0, Ones)
            SQAP (Local0)
        }
    }

    Method (SYNS, 2, NotSerialized)
    {
        If (!UCPY (Arg0, XADR (TMVL), Arg1, 16)) { Return (Zero - 14) }
        Local0 = XVWD (XADR (TMVL), Ones)
        Local1 = XVWD (XADR (TMVL) + 8, Ones)
        If (Local0 > 0x7FFFFFFFFFFFFFFF / 1000000000 || Local1 >= 1000000000)
        {
            Return (Zero - 22)
        }
        If (!(Local0 || Local1)) { Return (Zero) }
        XSTQ (Arg0 + TSRM, XVWD (XVWD (Arg0 + TSFR, Ones) + 9 * 8, Ones)) // rem
        Return (SLIN (Arg0, MNOW () + Local0 * 1000000000 + Local1))
    }

    Name (SLRB, Buffer (16) {}) // struct timespec left in an interrupted sleep

    // A signal interrupted the sleep of Arg0: store the time left in its
    // rem argument, as Linux does for relative sleeps. Callers such as
    // ncurses' napms retry with it after EINTR.
    Method (SLRM, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSRM, Ones)
        XSTQ (Arg0 + TSRM, Zero)
        If (!Local0) { Return () }
        Local1 = XVWD (Arg0 + TSDL, Ones)
        Local2 = MNOW ()
        Local3 = Zero
        If (Local1 > Local2) { Local3 = Local1 - Local2 }
        XSTQ (XADR (SLRB), Local3 / 1000000000)
        XSTQ (XADR (SLRB) + 8, Local3 % 1000000000)
        UCOP (Arg0, Local0, XADR (SLRB), 16)
    }

    // Queue Arg0 on the ordered sleep list until monotonic time Arg1.
    Method (SLIN, 2, NotSerialized)
    {
        XSTQ (Arg0 + TSDL, Arg1)
        Local3 = Zero
        Local4 = SLHD
        While (Local4)
        {
            If (XVWD (Local4 + TSDL, Ones) > Arg1) { Break }
            Local3 = Local4
            Local4 = XVWD (Local4, Ones)
        }
        XVWD (Arg0, Local4)
        If (Local3) { XVWD (Local3, Arg0) }
        Else { SLHD = Arg0 }
        Return (Ones)
    }

    // CLOCK_REALTIME is the CMOS time read once plus the monotonic clock,
    // so it has nanosecond resolution and never steps.
    Name (RTOK, Zero)
    Name (RTBS, Zero) // Realtime minus monotonic, in ns

    // Current value of clock Arg1 in ns, Ones for an unsupported clock or
    // Ones - 1 when the CMOS clock cannot be read.
    Method (CKNS, 2, NotSerialized)
    {
        If (Arg1 == Zero || Arg1 == 5) // REALTIME, REALTIME_COARSE
        {
            If (!RTOK)
            {
                Local0 = SYTM ()
                If (Local0 == Ones) { Return (Ones - One) }
                RTBS = Local0 * 1000000000 - MNOW ()
                RTOK = One
                VDUP ()
            }
            Return (RTBS + MNOW ())
        }
        // MONOTONIC, MONOTONIC_RAW, MONOTONIC_COARSE and BOOTTIME
        If (Arg1 == One || Arg1 == 4 || Arg1 == 6 || Arg1 == 7) { Return (MNOW ()) }
        // PROCESS_CPUTIME_ID; THREAD_CPUTIME_ID also reports the whole process.
        If (Arg1 == 2 || Arg1 == 3)
        {
            Local0 = XVWD (Arg0 + TSPR, Ones)
            If (!Local0) { Return (Zero) }
            Return (PCNS (XVWD (Local0 + PRTM, Ones) + XVWD (Local0 + PRSY, Ones)))
        }
        Return (Ones)
    }

    // The vDSO (kernel/vdso.c, embedded as VDSO) serves clock_gettime,
    // gettimeofday and time in user mode from a data page the kernel keeps:
    // flags (+0: 1 monotonic, 2 realtime), TMBS (+8), CTMH (+16) and RTBS
    // (+24). Both live in a kernel-held memfd, page 0 the data and the image
    // after it, so fork, munmap and exit treat them as shared pages.
    Name (VDMF, Zero) // The memfd open description, Ones when unavailable
    Name (VDDP, Zero) // Direct-map address of the data page
    Name (VDEX, Zero) // User address of the image ELLD mapped, for UXAV

    Method (VDUP, 0, NotSerialized)
    {
        If (!VDDP) { Return (Zero) }
        XSTQ (VDDP + 8, TMBS)
        XSTQ (VDDP + 16, CTMH)
        XSTQ (VDDP + 24, RTBS)
        Local0 = Zero
        If (CTMH && TMBS)
        {
            Local0 = One
            If (RTOK) { Local0 |= 2 }
        }
        XSTQ (VDDP, Local0)
        Return (Zero)
    }

    // Build the memfd on first use. Returns one when it is ready.
    Method (VDIN, 0, NotSerialized)
    {
        If (VDMF == Ones) { Return (Zero) }
        If (VDMF) { Return (One) }
        VDMF = Ones
        Local0 = PALC ()
        If (!Local0) { Return (Zero) }
        Local0 += HHDO
        XCLR (Local0)
        XSTQ (Local0, XADR (MFND))
        XSTQ (Local0 + 16, One) // The kernel's reference, never dropped
        Local1 = SizeOf (VDSO)
        XSTQ (Local0 + 24, PGSZ + ((Local1 + PGSZ - One) & ~(PGSZ - One)))
        XSTQ (Local0 + MFSL, 15) // SEAL, SHRINK, GROW and WRITE
        Local2 = MFPA (Local0, Zero, One)
        If (!Local2) { Return (Zero) }
        Local3 = Zero
        While (Local3 < Local1)
        {
            Local2 = MFPA (Local0, One + Local3 / PGSZ, One)
            If (!Local2) { Return (Zero) }
            Local4 = Local1 - Local3
            If (Local4 > PGSZ) { Local4 = PGSZ }
            XMOV (HHDO + Local2, XADR (VDSO) + Local3, Local4)
            Local3 += PGSZ
        }
        VDDP = HHDO + MFPA (Local0, Zero, Zero)
        CKNS (Zero, Zero) // Read the RTC now, so the realtime clock is served too.
        VDUP ()
        VDMF = Local0
        Return (One)
    }

    // Map the data page and the image below the stack of the task being
    // built. VDEX is its address, or zero to leave AT_SYSINFO_EHDR out.
    Method (VDMP, 1, NotSerialized)
    {
        VDEX = Zero
        If (!VDIN ()) { Return (Zero) }
        Local0 = XVWD (VDMF + 24, Ones)
        Local1 = UFND (Arg0, Local0)
        If (!Local1) { Return (Zero) }
        Local2 = USER
        If (XNXE ()) { Local2 |= NOEX }
        If (!MFMP (Arg0, Local1, PGSZ, Local2, VDMF, Zero)) { Return (Zero) }
        If (!MFMP (Arg0, Local1 + PGSZ, Local0 - PGSZ, USER, VDMF, PGSZ)) { Return (Zero) }
        VDEX = Local1 + PGSZ
        Return (Zero)
    }

    Method (CKGT, 3, NotSerialized)
    {
        Local0 = CKNS (Arg0, Arg1 & 0xFFFFFFFF)
        If (Local0 == Ones) { Return (Zero - 22) }
        If (Local0 == Ones - One) { Return (Zero - 5) }
        XSTQ (XADR (TMVL), Local0 / 1000000000)
        XSTQ (XADR (TMVL) + 8, Local0 % 1000000000)
        If (!UCOP (Arg0, Arg2, XADR (TMVL), 16)) { Return (Zero - 14) }
        Return (Zero)
    }

    Method (CKRS, 3, NotSerialized)
    {
        Arg1 &= 0xFFFFFFFF
        If (Arg1 > 7) { Return (Zero - 22) }
        If (!Arg2) { Return (Zero) }
        XSTQ (XADR (TMVL), Zero)
        XSTQ (XADR (TMVL) + 8, One)
        If (!UCOP (Arg0, Arg2, XADR (TMVL), 16)) { Return (Zero - 14) }
        Return (Zero)
    }

    // clock_nanosleep (task, clock, flags, request): CLOCK_REALTIME,
    // CLOCK_MONOTONIC and CLOCK_BOOTTIME, relative or TIMER_ABSTIME.
    Method (SYCN, 4, NotSerialized)
    {
        Arg1 &= 0xFFFFFFFF
        If (Arg1 != Zero && Arg1 != One && Arg1 != 7) { Return (Zero - 22) }
        If (!UCPY (Arg0, XADR (TMVL), Arg3, 16)) { Return (Zero - 14) }
        Local0 = XVWD (XADR (TMVL), Ones)
        Local1 = XVWD (XADR (TMVL) + 8, Ones)
        If (Local0 > 0x7FFFFFFFFFFFFFFF / 1000000000 || Local1 >= 1000000000)
        {
            Return (Zero - 22)
        }
        Local2 = Local0 * 1000000000 + Local1
        If (Arg2 & One) // TIMER_ABSTIME
        {
            If (!Arg1)
            {
                If (CKNS (Arg0, Zero) == Ones - One) { Return (Zero - 5) }
                // Before the epoch offset means the deadline has passed.
                If (Local2 <= RTBS) { Return (Zero) }
                Local2 -= RTBS
            }
            If (Local2 <= MNOW ()) { Return (Zero) }
            XSTQ (Arg0 + TSRM, Zero) // An absolute sleep leaves rem alone.
            Return (SLIN (Arg0, Local2))
        }
        If (!Local2) { Return (Zero) }
        XSTQ (Arg0 + TSRM, XVWD (XVWD (Arg0 + TSFR, Ones) + 5 * 8, Ones)) // rem
        Return (SLIN (Arg0, MNOW () + Local2))
    }

    // membarrier: QUERY, REGISTER_PRIVATE_EXPEDITED and PRIVATE_EXPEDITED.
    // The TLB shootdown IPI serializes every other CPU running this address
    // space, which is the barrier the private command promises.
    Name (GCBF, Buffer (8) {}) // getcpu result

    Method (SYMB, 3, NotSerialized)
    {
        If (Arg2) { Return (Zero - 22) }
        If (Arg1 == Zero) { Return (0x18) }
        If (Arg1 == 16)
        {
            XSTQ (TGRL (Arg0) + TSMB, One)
            Return (Zero)
        }
        If (Arg1 == 8)
        {
            If (!XVWD (TGRL (Arg0) + TSMB, Ones)) { Return (Zero - One) } // EPERM
            XTLB (XVWD (Arg0 + TSCR, Ones))
            Return (Zero)
        }
        Return (Zero - 22)
    }

    Name (PLHD, Zero) // Tasks waiting in poll
    Name (PLEV, Buffer (8) {}) // Linux x86-64 struct pollfd
    Name (PLMX, 1024)

    // Return the supported event mask for a descriptor.
    Method (PRDY, 2, NotSerialized)
    {
        // Each answer also adds what it depends on to PDEP; see SKCG.
        If (Arg1 >> 31) { Return (Zero) } // Negative descriptors are ignored.
        If (!Arg1 && SSTD (Arg0, Arg1))
        {
            PDEP = Ones
            If (!KRDY) { Return (8) } // POLLERR
            If (KBHD != KEND) { Return (0x41) } // POLLIN | POLLRDNORM
            Return (Zero)
        }
        If (SSTD (Arg0, Arg1)) { Return (0x104) } // POLLOUT | POLLWRNORM
        Local0 = UFDL (Arg0, Arg1)
        If (!Local0) { Return (0x20) } // POLLNVAL
        If (XVWD (Local0, Ones) == XADR (SKND))
        {
            PDEP |= SKDP (Local0)
            Return (SKRD (Local0))
        }
        If (XVWD (Local0, Ones) == XADR (INND))
        {
            PDEP = Ones
            Return (INRD (Local0))
        }
        If (DVSP (XVWD (Local0, Ones))) { Return (0x145) }
        If (XVWD (Local0, Ones) == XADR (EPND))
        {
            If (EPSN (Arg0, Local0, Zero, One, One)) { Return (0x41) }
            Return (Zero)
        }
        If (XVWD (Local0, Ones) == XADR (EFND))
        {
            PDEP |= PDHB (Local0)
            Local1 = XVWD (Local0 + EFCT, Ones)
            Local2 = Zero
            If (Local1) { Local2 = 0x41 } // POLLIN | POLLRDNORM
            If (Local1 < Ones - One) { Local2 |= 0x104 } // POLLOUT | POLLWRNORM
            Return (Local2)
        }
        If (Local0 == MSOP)
        {
            PDEP = Ones
            If (MSHD != MSTL) { Return (0x41) }
            Return (Zero)
        }
        If (Local0 == KSOP)
        {
            PDEP = Ones
            If (KSHD != KSTL) { Return (0x41) }
            Return (Zero)
        }
        Return (0x145) // Regular VFS nodes are always ready, including at EOF.
    }

    Method (PSCN, 3, NotSerialized)
    {
        If (Arg2 > PLMX) { Return (Zero - 22) }
        If (!URNG (Arg0, Arg1, Arg2 * 8, WRIT)) { Return (Zero - 14) }
        Local0 = XADR (PLEV)
        Local1 = Zero
        While (Arg2)
        {
            If (!UCPY (Arg0, Local0, Arg1, 6)) { Return (Zero - 14) }
            Local2 = XVWD (Local0, Ones)
            Local3 = PRDY (Arg0, Local2 & 0xFFFFFFFF)
            Local3 &= ((Local2 >> 32) & 0xFFFF) | 0x38 // ERR, HUP, NVAL
            XSTB (Local0 + 6, Local3 & 0xFF)
            XSTB (Local0 + 7, Local3 >> 8)
            If (!UCOP (Arg0, Arg1 + 6, Local0 + 6, 2)) { Return (Zero - 14) }
            If (Local3) { Increment (Local1) }
            Arg1 += 8
            Decrement (Arg2)
        }
        Return (Local1)
    }

    // Recheck poll and epoll waiters: all of them after an untracked
    // readiness change (Arg0 set), otherwise those whose signature meets the
    // changed objects Arg1 (see SKCG) and those whose deadline has passed.
    Method (PWAK, 2, NotSerialized)
    {
        Local0 = Zero
        Local1 = PLHD
        If (!Local1) { Return () }
        Local5 = MNOW ()
        While (Local1)
        {
            Local2 = XVWD (Local1, Ones)
            If (!Arg0 && Local5 < XVWD (Local1 + TSDL, Ones) &&
                !(XVWD (Local1 + TSPD, Ones) & Arg1))
            {
                Increment (PWSK)
                Local0 = Local1
                Local1 = Local2
                Continue
            }
            Increment (PWSC)
            Local3 = XVWD (Local1 + TSFR, Ones)
            Local6 = XVWD (Local3 + 14 * 8, Ones) // Syscall number while blocked
            PDEP = Zero
            If (Local6 == 232 || Local6 == 281)
            {
                Local4 = EPSC (Local1, XVWD (Local3 + 8 * 8, Ones), XVWD (Local3 + 9 * 8, Ones),
                    XVWD (Local3 + 12 * 8, Ones))
            }
            Else
            {
                Local4 = PSCN (Local1, XVWD (Local3 + 8 * 8, Ones),
                    XVWD (Local3 + 9 * 8, Ones))
            }
            XSTQ (Local1 + TSPD, PDEP)
            If (Local4 || Local5 >= XVWD (Local1 + TSDL, Ones))
            {
                If (Local0) { XSTQ (Local0, Local2) }
                Else { PLHD = Local2 }
                XSTQ (Local3 + 14 * 8, Local4)
                SQAP (Local1)
            }
            Else { Local0 = Local1 }
            Local1 = Local2
        }
    }

    // A deadline of Ones means an indefinite wait.
    Method (SYPL, 3, NotSerialized)
    {
        PDEP = Zero
        Local0 = PSCN (Arg0, XVWD (Arg1 + 8 * 8, Ones),
            XVWD (Arg1 + 9 * 8, Ones))
        If (Local0 || Arg2 <= MNOW ()) { Return (Local0) }
        XSTQ (Arg0 + TSPD, PDEP)
        XSTQ (Arg0 + TSDL, Arg2)
        XSTQ (Arg0, PLHD)
        PLHD = Arg0
        Return (Ones)
    }

    Method (SYPP, 2, NotSerialized)
    {
        If (XVWD (Arg1 + 5 * 8, Ones)) // R10 signal mask, R8 its size
        {
            Local0 = SGTM (Arg0, XVWD (Arg1 + 5 * 8, Ones), XVWD (Arg1 + 7 * 8, Ones))
            If (Local0) { Return (Local0) }
        }
        Local0 = XVWD (Arg1 + 12 * 8, Ones)
        Local1 = Ones
        If (Local0)
        {
            If (!UCPY (Arg0, XADR (TMVL), Local0, 16)) { Return (Zero - 14) }
            Local2 = XVWD (XADR (TMVL), Ones)
            Local3 = XVWD (XADR (TMVL) + 8, Ones)
            If (Local2 > 0x7FFFFFFFFFFFFFFF / 1000000000 || Local3 >= 1000000000)
            {
                Return (Zero - 22)
            }
            Local1 = MNOW () + Local2 * 1000000000 + Local3
        }
        Return (SYPL (Arg0, Arg1, Local1))
    }

    // epoll instances are open descriptions marked by EPND. Their interest
    // list is an array of EPMX entries of 32 bytes: descriptor + 1, event
    // mask, user data and the open description that was registered.
    // Readiness is level-triggered and comes from PRDY, so EPOLLET reports
    // like level-triggered mode. EPOLLONESHOT disarms an entry once reported.
    Name (EPND, Buffer (432) {}) // epoll vnode identity; VNSL bytes, see MFND
    Name (EPEN, 48) // Interest array, allocated on first EPOLL_CTL_ADD
    Name (EPMX, 1024)
    Name (EPHW, 56) // Entries in use are all below this index
    Name (EPEV, Buffer (12) {}) // Packed Linux x86-64 struct epoll_event

    Method (EPCR, 2, NotSerialized)
    {
        If (Arg1 & ~0x80000) { Return (Zero - 22) } // Only EPOLL_CLOEXEC
        Local0 = PALC ()
        If (!Local0) { Return (Zero - 12) }
        Local0 += HHDO
        XCLR (Local0)
        XSTQ (Local0, XADR (EPND))
        XSTQ (Local0 + 16, One)
        XSTQ (Local0 + 40, 2) // O_RDWR
        Local1 = FINS (Arg0, Local0, Arg1)
        If (Local1 >= Zero - 4095) { FREL (Local0) }
        Return (Local1)
    }

    // Final close of an epoll description.
    Method (EPDL, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + EPEN, Ones)
        If (Local0) { VUNM (Local0, EPMX * 32) }
        PDEL (Arg0 - HHDO)
    }

    // epoll_ctl (task, epfd, op, fd, event)
    Method (EPCT, 5, NotSerialized)
    {
        Arg1 &= 0xFFFFFFFF
        Arg3 &= 0xFFFFFFFF
        Local0 = UFDL (Arg0, Arg1)
        If (!Local0) { Return (Zero - 9) }
        Local1 = UFDL (Arg0, Arg3)
        If (!Local1 && !SSTD (Arg0, Arg3)) { Return (Zero - 9) }
        If (XVWD (Local0, Ones) != XADR (EPND)) { Return (Zero - 22) }
        If (Local1 == Local0) { Return (Zero - 22) }
        If (Local1)
        {
            // Only descriptors with real readiness: sockets, pipes, terminals
            // and the input devices. Regular files are EPERM, as on Linux.
            If (!SKLK (XVWD (Local1, Ones)) && XVWD (Local1, Ones) != XADR (EFND))
            {
                If (Local1 != KSOP)
                {
                    If (Local1 != MSOP) { Return (Zero - One) }
                }
            }
        }
        If (Arg2 < One || Arg2 > 3) { Return (Zero - 22) }
        Local3 = Zero
        Local4 = Zero
        If (Arg2 != 2)
        {
            If (!UCPY (Arg0, XADR (EPEV), Arg4, 12)) { Return (Zero - 14) }
            Local3 = XVWD (XADR (EPEV), Ones) & 0xFFFFFFFF
            Local4 = XVWD (XADR (EPEV) + 4, Ones)
        }
        Local2 = XVWD (Local0 + EPEN, Ones)
        If (!Local2)
        {
            If (Arg2 != One) { Return (Zero - 2) }
            Local5 = WRIT
            If (XNXE ()) { Local5 |= NOEX }
            Local2 = VALL (EPMX * 32, Local5)
            If (!Local2) { Return (Zero - 12) }
            XSTQ (Local0 + EPEN, Local2)
        }
        Arg1 = Local0 // The epoll description; the descriptor is no longer needed.
        Local5 = Ones // Matching entry
        Local6 = Ones // First free entry
        Local7 = Zero
        While (Local7 < XVWD (Arg1 + EPHW, Ones))
        {
            Local0 = Local2 + Local7 * 32
            If (!XVWD (Local0, Ones))
            {
                If (Local6 == Ones) { Local6 = Local0 }
            }
            ElseIf (XVWD (Local0, Ones) == Arg3 + One)
            {
                If (XVWD (Local0 + 24, Ones) == Local1) { Local5 = Local0 }
            }
            Increment (Local7)
        }
        If (Arg2 == One)
        {
            If (Local5 != Ones) { Return (Zero - 17) } // EEXIST
            If (Local6 == Ones)
            {
                Local7 = XVWD (Arg1 + EPHW, Ones)
                If (Local7 >= EPMX) { Return (Zero - 28) } // ENOSPC
                Local6 = Local2 + Local7 * 32
                XSTQ (Arg1 + EPHW, Local7 + One)
            }
            XSTQ (Local6, Arg3 + One)
            XSTQ (Local6 + 8, Local3)
            XSTQ (Local6 + 16, Local4)
            XSTQ (Local6 + 24, Local1)
            SKCG (Arg1)
            Return (Zero)
        }
        If (Local5 == Ones) { Return (Zero - 2) } // ENOENT
        If (Arg2 == 2)
        {
            XMOV (Local5, XADR (EXZR), 32)
            // Trailing free entries no longer need scanning.
            Local7 = XVWD (Arg1 + EPHW, Ones)
            // && does not short-circuit: test Local7 first, or the read at
            // index -1 faults when the table starts a mapping.
            While (Local7)
            {
                If (XVWD (Local2 + (Local7 - One) * 32, Ones)) { Break }
                Decrement (Local7)
            }
            XSTQ (Arg1 + EPHW, Local7)
            Return (Zero)
        }
        XSTQ (Local5 + 8, Local3)
        XSTQ (Local5 + 16, Local4)
        SKCG (Arg1)
        Return (Zero)
    }

    // Collect up to Arg3 ready events of epoll description Arg1 into user
    // memory at Arg2. With Arg4 set, only report whether any is ready.
    // EPOLLET keeps the readiness last seen in bits 32-47 of the entry mask
    // and reports only bits that have risen since, so an entry that stays
    // ready (a writable socket) is reported once instead of on every call.
    // Only real scans (Arg4 Zero) record what they saw.
    Method (EPSN, 5, NotSerialized)
    {
        PDEP |= PDHB (Arg1) // epoll_ctl on this instance marks it
        Local0 = XVWD (Arg1 + EPEN, Ones)
        If (!Local0) { Return (Zero) }
        Local1 = Zero // Events reported
        Local2 = Zero
        While (Local2 < XVWD (Arg1 + EPHW, Ones) && Local1 < Arg3)
        {
            Local3 = Local0 + Local2 * 32
            Local4 = XVWD (Local3, Ones)
            Local5 = XVWD (Local3 + 8, Ones)
            Local6 = Zero
            // Disarmed one-shot entries carry only flag bits.
            If (Local4 && (Local5 & 0x0FFFFFFF))
            {
                // Skip entries whose descriptor now names another file.
                If (UFDL (Arg0, Local4 - One) == XVWD (Local3 + 24, Ones))
                {
                    // EPOLLERR and EPOLLHUP are always reported.
                    Local6 = PRDY (Arg0, Local4 - One) & ((Local5 & 0xFFFF) | 0x18)
                    If (Local5 & 0x80000000) // EPOLLET
                    {
                        Local7 = Local6 & ~((Local5 >> 32) & 0xFFFF)
                        If (!Arg4) { XSTQ (Local3 + 8, (Local5 & 0xFFFFFFFF) | (Local6 << 32)) }
                        If (Local6 && !Local7) { Increment (EPET) }
                        If (!Local7) { Local6 = Zero }
                    }
                }
            }
            If (Local6)
            {
                If (Arg4) { Return (One) }
                If (!Local1) { EPLM = Local6 }
                XSTQ (XADR (EPEV), Local6)
                XSTQ (XADR (EPEV) + 4, XVWD (Local3 + 16, Ones))
                If (!UCOP (Arg0, Arg2 + Local1 * 12, XADR (EPEV), 12)) { Return (Zero - 14) }
                If (Local5 & 0x40000000) { XSTQ (Local3 + 8, Local5 & 0xF0000000) } // EPOLLONESHOT
                Increment (Local1)
            }
            Increment (Local2)
        }
        Return (Local1)
    }

    // One scan for epoll_wait and epoll_pwait, also run by PWAK.
    Method (EPSC, 4, NotSerialized)
    {
        Local0 = UFDL (Arg0, Arg1 & 0xFFFFFFFF)
        If (!Local0) { Return (Zero - 9) }
        If (XVWD (Local0, Ones) != XADR (EPND)) { Return (Zero - 22) }
        Arg3 &= 0xFFFFFFFF
        If (!Arg3 || Arg3 > 0x7FFFFFFF / 12) { Return (Zero - 22) }
        If (!URNG (Arg0, Arg2, Arg3 * 12, WRIT)) { Return (Zero - 14) }
        Return (EPSN (Arg0, Local0, Arg2, Arg3, Zero))
    }

    // epoll_wait and epoll_pwait; R10 is the timeout in milliseconds,
    // negative for an indefinite wait. epoll_pwait's R8 and R9 are a signal
    // mask for the wait and its size.
    Method (EPWT, 2, NotSerialized)
    {
        If (XVWD (Arg1 + 14 * 8, Ones) == 281 && XVWD (Arg1 + 7 * 8, Ones))
        {
            Local0 = SGTM (Arg0, XVWD (Arg1 + 7 * 8, Ones), XVWD (Arg1 + 6 * 8, Ones))
            If (Local0) { Return (Local0) }
        }
        Local0 = XVWD (Arg1 + 5 * 8, Ones) & 0xFFFFFFFF
        Local1 = Ones
        If (!(Local0 >> 31)) { Local1 = MNOW () + Local0 * 1000000 }
        PDEP = Zero
        Local2 = EPSC (Arg0, XVWD (Arg1 + 8 * 8, Ones), XVWD (Arg1 + 9 * 8, Ones),
            XVWD (Arg1 + 12 * 8, Ones))
        If (Local2)
        {
            Increment (EPIM)
            EPLT = XVWD (Arg0 + TSTD, Ones)
            If (!EPLT && XVWD (Arg0 + TSPR, Ones)) { EPLT = XVWD (XVWD (Arg0 + TSPR, Ones) + PRID, Ones) }
            Return (Local2)
        }
        If (Local1 <= MNOW ())
        {
            Increment (EPZT)
            Return (Local2)
        }
        Increment (EPBL)
        XSTQ (Arg0 + TSPD, PDEP)
        XSTQ (Arg0 + TSDL, Local1)
        XSTQ (Arg0, PLHD)
        PLHD = Arg0
        Return (Ones)
    }

    // eventfd: an open description marked by EFND with a 64-bit counter.
    // Blocking reads and writes wait on the socket list and retry when XWKA
    // reports a change, which also rechecks poll and epoll waiters.
    Name (EFND, Buffer (432) {}) // eventfd vnode identity; VNSL bytes, see MFND
    Name (EFCT, 48) // Counter
    Name (EFSM, 56) // EFD_SEMAPHORE
    Name (EFBF, Buffer (8) {})

    Method (EFCR, 3, NotSerialized)
    {
        If (Arg2 & ~0x80801) { Return (Zero - 22) } // EFD_CLOEXEC, EFD_NONBLOCK, EFD_SEMAPHORE
        Local0 = PALC ()
        If (!Local0) { Return (Zero - 12) }
        Local0 += HHDO
        XCLR (Local0)
        XSTQ (Local0, XADR (EFND))
        XSTQ (Local0 + 16, One)
        XSTQ (Local0 + 40, 2 | (Arg2 & 0x800)) // O_RDWR
        XSTQ (Local0 + EFCT, Arg1 & 0xFFFFFFFF)
        XSTQ (Local0 + EFSM, Arg2 & One)
        Local1 = FINS (Arg0, Local0, Arg2)
        If (Local1 >= Zero - 4095) { FREL (Local0) }
        Return (Local1)
    }

    // Read (Arg4 zero) or write eight bytes. Ones means the caller blocks.
    Method (EFIO, 5, NotSerialized)
    {
        If (Arg3 < 8) { Return (Zero - 22) }
        Local2 = XVWD (Arg1 + 40, Ones) & 0x800 // O_NONBLOCK
        Local1 = XVWD (Arg1 + EFCT, Ones)
        If (Arg4)
        {
            If (!UCPY (Arg0, XADR (EFBF), Arg2, 8)) { Return (Zero - 14) }
            Local0 = XVWD (XADR (EFBF), Ones)
            If (Local0 == Ones) { Return (Zero - 22) }
            // The counter holds at most 0xFFFFFFFFFFFFFFFE.
            If (Local0 > Ones - One - Local1)
            {
                If (Local2) { Return (Zero - 11) } // EAGAIN
                Return (Ones)
            }
            XSTQ (Arg1 + EFCT, Local1 + Local0)
            If (Local0) { SKCG (Arg1) }
            Return (8)
        }
        If (!Local1)
        {
            If (Local2) { Return (Zero - 11) }
            Return (Ones)
        }
        Local0 = Local1
        If (XVWD (Arg1 + EFSM, Ones)) { Local0 = One }
        XSTQ (XADR (EFBF), Local0)
        If (!UCOP (Arg0, Arg2, XADR (EFBF), 8)) { Return (Zero - 14) }
        XSTQ (Arg1 + EFCT, Local1 - Local0)
        SKCG (Arg1) // A blocked writer may fit now.
        Return (8)
    }

    // Socket endpoints share the open-description header used by VFS files.
    Name (SKND, Buffer (432) {}) // Socket vnode identity; VNSL bytes, see MFND
    Name (SKHD, Zero) // Bound endpoints
    Name (SKAD, Buffer (110) {})
    Name (SKAL, Buffer (4) {})
    Name (SKST, 40)  // 0 unconnected, 1 listening, 2 connected
    Name (SKFL, 48)  // O_NONBLOCK
    Name (SKPR, 56)  // Connected peer, cleared on final close
    Name (SKNX, 64)  // Bound-list link
    Name (SKLN, 72)  // Address length, including AF_UNIX
    Name (SKQH, 80)  // Pending connections, in FIFO order
    Name (SKQT, 88)
    Name (SKQN, 96)
    Name (SKQM, 104)
    Name (SKQL, 112) // Queue link on a pending endpoint
    Name (SKRH, 120) // Receive ring head
    Name (SKRT, 128) // Receive ring tail
    Name (SKNM, 136) // sockaddr_un
    Name (SKPI, 144) // Anonymous pipe endpoint: 1 read end, 2 write end
    Name (SKRB, 2376) // Receive ring data, SKMS + 1 bytes allocated on the first write
    Name (SKMS, 0x1FFFF) // Ring positions wrap at 128 KiB; one slot remains empty.
    Name (STTY, 2304) // Terminal stream role: 1 master, 2 slave
    Name (STTM, 2312) // Slave's Linux x86-64 termios (36 bytes)
    Name (STWS, 2352) // Slave's struct winsize (8 bytes)
    Name (STPG, 2408) // Slave's foreground process group, zero before TIOCSCTTY
    Name (STSI, 2416) // Session the slave is the controlling terminal of, or zero
    Name (SKAH, 2360) // First queued descriptor record
    Name (SKAT, 2368) // Last queued descriptor record
    // Socket type: 0 byte stream; 2 (SOCK_DGRAM pair) or 5 (SOCK_SEQPACKET)
    // keep message boundaries. Each message sits in the receive ring behind an
    // 8-byte header: little-endian length, then the sender's pid; see MSGS
    // and MSGR.
    Name (SKTY, 2384)
    Name (SKPC, 2392) // SO_PASSCRED
    Name (SKOW, 2400) // Creator's pid, reported to the peer by SO_PEERCRED
    Name (SKSD, 2424) // shutdown(): 1 SHUT_RD, 2 SHUT_WR
    Name (STDF, Buffer (36)
    {
        0x00, 0x05, 0x00, 0x00, // ICRNL | IXON
        0x05, 0x00, 0x00, 0x00, // OPOST | ONLCR
        0xBF, 0x00, 0x00, 0x00, // B38400 | CS8 | CREAD
        0x3B, 0x8A, 0x00, 0x00, // ISIG | ICANON | ECHO | ECHOE | ECHOK | ECHOCTL | ECHOKE | IEXTEN
        0, 3, 28, 127, 21, 4, 0, 1, 0, 17, 19, 26, 0, 18, 15, 23, 22, 0, 0, 0
    })
    Name (SKWH, Zero) // Tasks waiting for socket I/O
    // Filtered wakeups. XWKA () makes SKNT recheck every poll, epoll and
    // socket I/O waiter. Hot paths that know which object changed call SKCG
    // instead, which sets that object's signature bit (XWKB). Both marks are
    // native atomics (boot.c), so code without the scheduler lock may set
    // them; SKNT takes them under it. Each waiter keeps a
    // 64-bit signature of the objects its readiness depends on (TSPD, TSSD),
    // and SKNT rechecks only the waiters whose signature meets the marks. A
    // signature of Ones depends on everything. The readiness of a unix socket
    // or pipe end X comes from its own ring and from its peer's ring, so its
    // signature covers X and SKPR of X, and a ring change marks the ring's owner.
    Name (PDEP, Zero) // Signature accumulated by PRDY and EPSN during one scan

    Method (PDHB, 1, NotSerialized)
    {
        Return (One << (((Arg0 >> 6) ^ (Arg0 >> 12) ^ (Arg0 >> 18)) & 63))
    }

    // Readiness of object Arg0 may have changed.
    Method (SKCG, 1, NotSerialized)
    {
        XWKB (PDHB (Arg0))
    }

    // Signature of unix socket or pipe end Arg0: itself and its peer.
    Method (SKDP, 1, NotSerialized)
    {
        Local0 = PDHB (Arg0)
        Local1 = XVWD (Arg0 + SKPR, Ones)
        If (Local1) { Local0 |= PDHB (Local1) }
        Return (Local0)
    }

    // Signature for a task blocking in socket I/O on its descriptor in RDI.
    Method (SKWD, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSFR, Ones)
        Local1 = UFDL (Arg0, XVWD (Local0 + 8 * 8, Ones) & 0xFFFFFFFF)
        If (!Local1) { Return (Ones) }
        Local2 = XVWD (Local1, Ones)
        If (Local2 == XADR (SKND)) { Return (SKDP (Local1)) }
        If (Local2 == XADR (EFND)) { Return (PDHB (Local1)) }
        Return (Ones)
    }

    // Wakeup statistics, printed by KPDM: epoll calls that returned events at
    // once, returned empty without waiting, or blocked; EPOLLET reports held
    // back; waiter rechecks done and skipped; SKNT passes and their cycles.
    Name (EPIM, Zero)
    Name (EPZT, Zero)
    Name (EPBL, Zero)
    Name (EPET, Zero)
    Name (EPLT, Zero) // Thread of the last immediate return
    Name (EPLM, Zero) // Events of its first reported entry
    Name (PWSC, Zero)
    Name (PWSK, Zero)
    Name (SKNP, Zero)
    Name (SKNC, Zero)

    // The terminal emulator resized slave Arg1: send SIGWINCH to its
    // foreground group. Before a session claims the terminal, every process
    // with it on stdin, stdout or stderr stands in for that group. SIGWINCH
    // is ignored by default.
    Method (STWN, 2, NotSerialized)
    {
        Local0 = XVWD (Arg1 + STPG, Ones)
        If (Local0)
        {
            SGPG (Arg0, Local0, 28, 0x80, Zero) // SI_KERNEL
            Return ()
        }
        Local0 = PRHD
        While (Local0)
        {
            Local1 = TGLV (XVWD (Local0 + PRTK, Ones))
            If (Local1)
            {
                Local2 = Zero
                While (Local2 < 3)
                {
                    If (UFDL (Local1, Local2) == Arg1)
                    {
                        SGQI (Local1, 28, 0x80, Zero) // SI_KERNEL
                        If (Local1 != Arg0 && SGPN (Local1)) { SGWK (Local1) }
                        Break
                    }
                    Increment (Local2)
                }
            }
            Local0 = XVWD (Local0, Ones)
        }
    }

    // The terminal emulator handles input editing on the master side.
    Method (STIO, 4, NotSerialized)
    {
        Local0 = XVWD (Arg1 + STTY, Ones)
        Local1 = XVWD (Arg1 + SKPR, Ones)
        If (Arg2 == 0x54F0) // Create a terminal on a fresh socket pair.
        {
            If (!Local1) { Return (Zero - 22) }
            If (Local0 || XVWD (Local1 + STTY, Ones) ||
                XVWD (Arg1 + SKST, Ones) != 2 || XVWD (Local1 + SKST, Ones) != 2)
            {
                Return (Zero - 22)
            }
            XSTQ (Arg1 + STTY, One)
            XSTQ (Local1 + STTY, 2)
            XMOV (Local1 + STTM, XADR (STDF), SizeOf (STDF))
            XSTQ (Local1 + STWS, 25 | (80 << 16))
            Return (Zero)
        }
        If (!Local0) { Return (Zero - 25) }
        Local2 = Arg1
        If (Local0 == One)
        {
            If (!Local1) { Return (Zero - 5) }
            Local2 = Local1
        }
        If (Arg2 == 0x5401) // TCGETS
        {
            If (!UCOP (Arg0, Arg3, Local2 + STTM, SizeOf (STDF))) { Return (Zero - 14) }
            Return (Zero)
        }
        If (Local0 == 2 && Arg2 >= 0x5402 && Arg2 <= 0x5404) // TCSETS, TCSETSW, TCSETSF
        {
            If (!URNG (Arg0, Arg3, SizeOf (STDF), Zero)) { Return (Zero - 14) }
            If (!UCPY (Arg0, Local2 + STTM, Arg3, SizeOf (STDF))) { Return (Zero - 14) }
            If (Arg2 == 0x5404)
            {
                XSTQ (Local2 + SKRH, XVWD (Local2 + SKRT, Ones))
                XWKA ()
            }
            Return (Zero)
        }
        If (Arg2 == 0x5413) // TIOCGWINSZ
        {
            If (!UCOP (Arg0, Arg3, Local2 + STWS, 8)) { Return (Zero - 14) }
            Return (Zero)
        }
        If (Arg2 == 0x5414 && Local0 == One) // TIOCSWINSZ
        {
            Local3 = XVWD (Local2 + STWS, Ones)
            If (!UCPY (Arg0, Local2 + STWS, Arg3, 8)) { Return (Zero - 14) }
            If (XVWD (Local2 + STWS, Ones) != Local3) { STWN (Arg0, Local2) }
            Return (Zero)
        }
        Local3 = XVWD (Arg0 + TSPR, Ones)
        Local4 = XVWD (Local3 + PRSI, Ones)
        If (Arg2 == 0x540E) // TIOCSCTTY: a session leader takes the terminal.
        {
            If (Local4 != XVWD (Local3 + PRID, Ones)) { Return (Zero - One) }
            XSTQ (Local2 + STSI, Local4)
            XSTQ (Local2 + STPG, XVWD (Local3 + PRPG, Ones))
            Return (Zero)
        }
        // The other job-control calls need the caller's controlling
        // terminal, or the master side.
        If (Local0 == 2 && XVWD (Local2 + STSI, Ones) != Local4) { Return (Zero - 25) }
        If (!XVWD (Local2 + STSI, Ones)) { Return (Zero - 25) }
        If (Arg2 == 0x540F || Arg2 == 0x5429) // TIOCGPGRP, TIOCGSID
        {
            Local5 = STPG
            If (Arg2 == 0x5429) { Local5 = STSI }
            XSTQ (XADR (STIB), XVWD (Local2 + Local5, Ones))
            If (!UCOP (Arg0, Arg3, XADR (STIB), 4)) { Return (Zero - 14) }
            Return (Zero)
        }
        If (Arg2 == 0x5410) // TIOCSPGRP
        {
            If (!UCPY (Arg0, XADR (STIB), Arg3, 4)) { Return (Zero - 14) }
            Local5 = XVWD (XADR (STIB), Ones) & 0xFFFFFFFF
            If (Local5 > 0x7FFFFFFF) { Return (Zero - 22) }
            If (!JCPX (Local5, XVWD (Local2 + STSI, Ones))) { Return (Zero - One) }
            XSTQ (Local2 + STPG, Local5)
            Return (Zero)
        }
        If (Arg2 == 0x5422) // TIOCNOTTY
        {
            If (Local4 == XVWD (Local3 + PRID, Ones))
            {
                STHU (Arg0, Local2, Zero)
            }
            Return (Zero)
        }
        Return (Zero - 25)
    }

    Name (STIB, Buffer (256) {})

    // The controlling session of slave Arg1 ends: SIGHUP and SIGCONT to its
    // foreground group, with Arg2 SIGHUP to its leader too, and the slave is
    // released. Arg0 is the calling task, or Zero.
    Method (STHU, 3, NotSerialized)
    {
        Local0 = XVWD (Arg1 + STSI, Ones)
        If (!Local0) { Return () }
        Local1 = XVWD (Arg1 + STPG, Ones)
        XSTQ (Arg1 + STSI, Zero)
        XSTQ (Arg1 + STPG, Zero)
        If (Local1)
        {
            SGPG (Arg0, Local1, One, 0x80, Zero)
            SGPG (Arg0, Local1, 18, 0x80, Zero)
        }
        If (!Arg2) { Return () }
        Local2 = JCFP (Local0)
        If (Local2)
        {
            If (XVWD (Local2 + PRPG, Ones) != Local1) { SGPR (Arg0, Local2, One, 0x80, Zero) }
        }
    }

    // Line discipline signals for a master write of Arg3 bytes at user
    // address Arg2 into slave Arg1. With ISIG and a foreground group, the
    // VINTR, VQUIT and VSUSP characters signal that group instead of being
    // queued, and flush pending input unless NOFLSH is set. Returns how many
    // leading bytes to write normally; Zero when the first byte was consumed.
    Method (STIS, 4, NotSerialized)
    {
        Local0 = XVWD (Arg1 + STTM + 12, Ones) & 0xFFFFFFFF // c_lflag
        If (!(Local0 & One)) { Return (Arg3) } // ISIG
        Local1 = XVWD (Arg1 + STPG, Ones)
        If (!Local1) { Return (Arg3) }
        If (Arg3 > SizeOf (STIB)) { Arg3 = SizeOf (STIB) }
        If (!UCPY (Arg0, XADR (STIB), Arg2, Arg3)) { Return (Arg3) } // The write faults.
        Local2 = Zero
        While (Local2 < Arg3)
        {
            Local3 = XBYT (XADR (STIB) + Local2)
            Local4 = Zero
            // c_cc starts at byte 17; zero is _POSIX_VDISABLE.
            If (Local3)
            {
                If (Local3 == XBYT (Arg1 + STTM + 17)) { Local4 = 2 } // VINTR: SIGINT
                ElseIf (Local3 == XBYT (Arg1 + STTM + 18)) { Local4 = 3 } // VQUIT: SIGQUIT
                ElseIf (Local3 == XBYT (Arg1 + STTM + 27)) { Local4 = 20 } // VSUSP: SIGTSTP
            }
            If (Local4)
            {
                If (Local2) { Return (Local2) }
                If (!(Local0 & 0x80)) // NOFLSH
                {
                    XSTQ (Arg1 + SKRH, XVWD (Arg1 + SKRT, Ones))
                    SKCG (Arg1)
                }
                SGPG (Arg0, Local1, Local4, 0x80, Zero) // SI_KERNEL
                Return (Zero)
            }
            Increment (Local2)
        }
        Return (Arg3)
    }

    // A read of slave Arg1 by task Arg0 from a background group of the
    // terminal's session: SIGTTIN to that group, then the read restarts
    // once the group is in the foreground. EIO when SIGTTIN is ignored or
    // blocked, or the group is orphaned. Zero when the read may proceed.
    Method (STBG, 2, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSPR, Ones)
        If (!Local0) { Return (Zero) }
        Local1 = XVWD (Arg1 + STSI, Ones)
        If (!Local1 || XVWD (Local0 + PRSI, Ones) != Local1) { Return (Zero) }
        Local2 = XVWD (Arg1 + STPG, Ones)
        Local3 = XVWD (Local0 + PRPG, Ones)
        If (!Local2 || Local2 == Local3) { Return (Zero) }
        If (SGIG (Arg0, 21) || (XVWD (Arg0 + TSMA, Ones) & 0x100000) || JCOR (Local3, Local1))
        {
            Return (Zero - 5)
        }
        SGPG (Arg0, Local3, 21, 0x80, Zero)
        Local4 = XVWD (Arg0 + TSFR, Ones)
        XSTQ (Arg0 + TSOR, XVWD (Local4 + 14 * 8, Ones) + One)
        Return (Zero - 4)
    }

    Method (SKFD, 2, NotSerialized)
    {
        Local0 = UFDL (Arg0, Arg1 & 0xFFFFFFFF)
        If (!Local0) { Return (Zero - 9) }
        If (XVWD (Local0, Ones) != XADR (SKND)) { Return (Zero - 88) }
        Return (Local0)
    }

    Method (SKNW, 1, NotSerialized)
    {
        Local0 = PALC ()
        If (!Local0) { Return (Zero) }
        Local0 += HHDO
        XCLR (Local0)
        XSTQ (Local0, XADR (SKND))
        XSTQ (Local0 + 16, One)
        XSTQ (Local0 + SKFL, Arg0 & 0x800)
        Return (Local0)
    }

    // Install a new open description, taking ownership only on success.
    Method (FINS, 3, NotSerialized)
    {
        Local0 = 3
        While (Local0 < FDLM)
        {
            Local1 = FDSA (Arg0, Local0)
            If (!XVWD (Local1, Ones))
            {
                XSTQ (Local1, Arg1)
                FDSC (Arg0, Local0, Arg2 & 0x80000)
                Return (Local0)
            }
            Increment (Local0)
        }
        Return (Zero - 24)
    }

    Method (SKUP, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + SKPR, Ones)
        If (Local0 && XVWD (Arg0 + STTY, Ones) == One) { STHU (Zero, Local0, One) }
        If (Local0)
        {
            XSTQ (Local0 + SKPR, Zero)
            XWKA ()
        }
        Local0 = XVWD (Arg0 + SKAH, Ones)
        While (Local0)
        {
            Local1 = XVWD (Local0, Ones)
            SKAF (Local0)
            Local0 = Local1
        }
        Local0 = XVWD (Arg0 + SKRB, Ones)
        If (Local0) { VUNM (Local0, SKMS + One) }
        PDEL (Arg0 - HHDO)
    }

    Method (SKCL, 1, NotSerialized)
    {
        If (XVWD (Arg0 + SKLN, Ones))
        {
            Local0 = Zero
            Local1 = SKHD
            While (Local1 != Arg0)
            {
                Local0 = Local1
                Local1 = XVWD (Local1 + SKNX, Ones)
            }
            Local2 = XVWD (Arg0 + SKNX, Ones)
            If (Local0) { XSTQ (Local0 + SKNX, Local2) }
            Else { SKHD = Local2 }
        }
        Local0 = XVWD (Arg0 + SKQH, Ones)
        While (Local0)
        {
            Local1 = XVWD (Local0 + SKQL, Ones)
            SKUP (Local0)
            Local0 = Local1
        }
        SKUP (Arg0)
    }

    Name (SKPF, Buffer (8) {})

    Method (SKPA, 3, NotSerialized)
    {
        If (!URNG (Arg0, Arg2, 8, WRIT)) { Return (Zero - 14) }
        Local0 = SKNW (Arg1)
        If (!Local0) { Return (Zero - 12) }
        Local1 = SKNW (Arg1)
        If (!Local1)
        {
            SKUP (Local0)
            Return (Zero - 12)
        }
        Local2 = FINS (Arg0, Local0, Arg1)
        If (Local2 >= Zero - 4095)
        {
            SKUP (Local0)
            SKUP (Local1)
            Return (Local2)
        }
        Local3 = FINS (Arg0, Local1, Arg1)
        If (Local3 >= Zero - 4095)
        {
            FDCL (FDSA (Arg0, Local2))
            SKUP (Local1)
            Return (Local3)
        }
        XSTQ (Local0 + SKST, 2)
        XSTQ (Local1 + SKST, 2)
        XSTQ (Local0 + SKPR, Local1)
        XSTQ (Local1 + SKPR, Local0)
        XSTQ (Local0 + SKOW, SKPD (Arg0))
        XSTQ (Local1 + SKOW, SKPD (Arg0))
        If ((Arg1 & 0xF) != One) // SOCK_DGRAM or SOCK_SEQPACKET
        {
            XSTQ (Local0 + SKTY, Arg1 & 0xF)
            XSTQ (Local1 + SKTY, Arg1 & 0xF)
        }
        XSTQ (XADR (SKPF), Local2 | (Local3 << 32))
        If (!UCOP (Arg0, Arg2, XADR (SKPF), 8))
        {
            FDCL (FDSA (Arg0, Local2))
            FDCL (FDSA (Arg0, Local3))
            Return (Zero - 14)
        }
        Return (Zero)
    }

    Method (SYPI, 4, NotSerialized)
    {
        If (Arg3 & ~0x80800) { Return (Zero - 22) }
        If (!URNG (Arg0, Arg2, 8, WRIT)) { Return (Zero - 14) }
        Local0 = SKNW (Arg3)
        If (!Local0) { Return (Zero - 12) }
        Local1 = SKNW (Arg3)
        If (!Local1)
        {
            SKUP (Local0)
            Return (Zero - 12)
        }
        XSTQ (Local0 + SKPI, One)
        XSTQ (Local1 + SKPI, 2)
        XSTQ (Local0 + SKST, 2)
        XSTQ (Local1 + SKST, 2)
        XSTQ (Local0 + SKPR, Local1)
        XSTQ (Local1 + SKPR, Local0)
        Local2 = FINS (Arg0, Local0, Arg3)
        If (Local2 >= Zero - 4095)
        {
            SKUP (Local0)
            SKUP (Local1)
            Return (Local2)
        }
        Local3 = FINS (Arg0, Local1, Arg3)
        If (Local3 >= Zero - 4095)
        {
            FDCL (FDSA (Arg0, Local2))
            SKUP (Local1)
            Return (Local3)
        }
        XSTQ (XADR (SKPF), Local2 | (Local3 << 32))
        If (!UCOP (Arg0, Arg2, XADR (SKPF), 8))
        {
            FDCL (FDSA (Arg0, Local2))
            FDCL (FDSA (Arg0, Local3))
            Return (Zero - 14)
        }
        Return (Zero)
    }

    Method (SKSO, 4, NotSerialized)
    {
        If (Arg1 == 2) { Return (INSO (Arg0, Arg2, Arg3)) } // AF_INET
        If (Arg1 != One) { Return (Zero - 97) } // AF_UNIX
        Local2 = Arg2 & ~0x80800
        If (Local2 != One && Local2 != 5) { Return (Zero - 94) } // SOCK_STREAM, SOCK_SEQPACKET
        If (Arg3) { Return (Zero - 93) }
        Local0 = SKNW (Arg2)
        If (!Local0) { Return (Zero - 12) }
        If (Local2 == 5) { XSTQ (Local0 + SKTY, 5) }
        XSTQ (Local0 + SKOW, SKPD (Arg0))
        Local1 = FINS (Arg0, Local0, Arg2)
        If (Local1 >= Zero - 4095) { SKUP (Local0) }
        Return (Local1)
    }

    Method (SKCP, 3, NotSerialized)
    {
        If (Arg2 < 3 || Arg2 > 110) { Return (Zero - 22) }
        Local0 = XADR (SKAD)
        If (!UCPY (Arg0, Local0, Arg1, Arg2)) { Return (Zero - 14) }
        If (XBYT (Local0) != One || XBYT (Local0 + One)) { Return (Zero - 22) }
        Local1 = XBYT (Local0 + 2)
        If (!Local1) { Return (Arg2) } // Abstract addresses retain embedded zeros.
        If (Local1 != 0x2F) { Return (Zero - 22) }
        Local1 = 3
        While (Local1 < Arg2 && XBYT (Local0 + Local1)) { Increment (Local1) }
        Return (Local1)
    }

    Method (SKFN, 1, NotSerialized)
    {
        Local0 = SKHD
        Local1 = XADR (SKAD)
        While (Local0)
        {
            If (XVWD (Local0 + SKLN, Ones) == Arg0)
            {
                Local2 = Zero
                While (Local2 < Arg0 &&
                    XBYT (Local1 + Local2) == XBYT (Local0 + SKNM + Local2))
                {
                    Increment (Local2)
                }
                If (Local2 == Arg0) { Return (Local0) }
            }
            Local0 = XVWD (Local0 + SKNX, Ones)
        }
        Return (Zero)
    }

    Method (SKBD, 4, NotSerialized)
    {
        Local0 = SKFD (Arg0, Arg1)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        If (XVWD (Local0 + SKLN, Ones) || XVWD (Local0 + SKST, Ones))
        {
            Return (Zero - 22)
        }
        Local1 = SKCP (Arg0, Arg2, Arg3)
        If (Local1 >= Zero - 4095) { Return (Local1) }
        If (SKFN (Local1)) { Return (Zero - 98) }
        XMOV (Local0 + SKNM, XADR (SKAD), Local1)
        XSTQ (Local0 + SKLN, Local1)
        XSTQ (Local0 + SKNX, SKHD)
        SKHD = Local0
        Return (Zero)
    }

    Method (SKLS, 3, NotSerialized)
    {
        Local0 = SKFD (Arg0, Arg1)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        If (!XVWD (Local0 + SKLN, Ones) || XVWD (Local0 + SKST, Ones) == 2)
        {
            Return (Zero - 22)
        }
        Arg2 &= 0xFFFFFFFF
        If (Arg2 > 32) { Arg2 = 32 }
        XSTQ (Local0 + SKQM, Arg2 + One)
        XSTQ (Local0 + SKST, One)
        Return (Zero)
    }

    Method (SKCO, 4, NotSerialized)
    {
        Local0 = SKFD (Arg0, Arg1)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        Local1 = XVWD (Local0 + SKST, Ones)
        If (Local1 == 2) { Return (Zero - 106) }
        If (Local1) { Return (Zero - 22) }
        Local1 = SKCP (Arg0, Arg2, Arg3)
        If (Local1 >= Zero - 4095) { Return (Local1) }
        Local2 = SKFN (Local1)
        If (!Local2)
        {
            If (XBYT (XADR (SKAD) + 2)) { Return (Zero - 2) }
            Return (Zero - 111)
        }
        If (XVWD (Local2 + SKST, Ones) != One) { Return (Zero - 111) }
        If (XVWD (Local2 + SKTY, Ones) != XVWD (Local0 + SKTY, Ones)) { Return (Zero - 91) } // EPROTOTYPE
        Local3 = XVWD (Local2 + SKQN, Ones)
        If (Local3 >= XVWD (Local2 + SKQM, Ones)) { Return (Zero - 11) }
        Local4 = SKNW (Zero)
        If (!Local4) { Return (Zero - 12) }
        XSTQ (Local4 + SKTY, XVWD (Local0 + SKTY, Ones))
        XSTQ (Local4 + SKOW, XVWD (Local2 + SKOW, Ones)) // The listener's creator
        XSTQ (Local0 + SKST, 2)
        XSTQ (Local4 + SKST, 2)
        XSTQ (Local0 + SKPR, Local4)
        XSTQ (Local4 + SKPR, Local0)
        Local5 = XVWD (Local2 + SKQT, Ones)
        If (Local5) { XSTQ (Local5 + SKQL, Local4) }
        Else { XSTQ (Local2 + SKQH, Local4) }
        XSTQ (Local2 + SKQT, Local4)
        XSTQ (Local2 + SKQN, Local3 + One)
        XWKA ()
        Return (Zero)
    }

    Method (SKAC, 5, NotSerialized)
    {
        If (Arg4 & ~0x80800) { Return (Zero - 22) }
        Local0 = SKFD (Arg0, Arg1)
        If (Local0 >= Zero - 4095) { Return (Local0) }
        If (XVWD (Local0 + SKST, Ones) != One) { Return (Zero - 22) }
        Local1 = XVWD (Local0 + SKQH, Ones)
        If (!Local1)
        {
            If (XVWD (Local0 + SKFL, Ones)) { Return (Zero - 11) }
            Return (Ones) // Block in the scheduler.
        }
        If (Arg2)
        {
            Local2 = XADR (SKAL)
            If (!UCPY (Arg0, Local2, Arg3, 4) || !URNG (Arg0, Arg3, 4, WRIT))
            {
                Return (Zero - 14)
            }
            Local3 = ELWD (Local2, Zero, 4)
            Local4 = XVWD (Local1 + SKPR, Ones)
            Local5 = 2
            Local6 = XADR (SKAD)
            XSTB (Local6, One)
            XSTB (Local6 + One, Zero)
            If (Local4) // LAnd evaluates both operands
            {
                If (XVWD (Local4 + SKLN, Ones))
                {
                    Local5 = XVWD (Local4 + SKLN, Ones)
                    Local6 = Local4 + SKNM
                }
            }
            If (Local3 > Local5) { Local3 = Local5 }
            XSTB (Local2, Local5)
            XSTB (Local2 + One, Zero)
            XSTB (Local2 + 2, Zero)
            XSTB (Local2 + 3, Zero)
            If (!UCOP (Arg0, Arg2, Local6, Local3) ||
                !UCOP (Arg0, Arg3, Local2, 4)) { Return (Zero - 14) }
        }
        Local2 = FINS (Arg0, Local1, Arg4)
        If (Local2 >= Zero - 4095) { Return (Local2) }
        Local3 = XVWD (Local1 + SKQL, Ones)
        XSTQ (Local0 + SKQH, Local3)
        If (!Local3) { XSTQ (Local0 + SKQT, Zero) }
        XSTQ (Local0 + SKQN, XVWD (Local0 + SKQN, Ones) - One)
        XSTQ (Local1 + SKQL, Zero)
        XSTQ (Local1 + SKFL, Arg4 & 0x800)
        Return (Local2)
    }

    // Message sockets (SKTY set). Segment lists live in SKQV as Linux iovecs;
    // MSGV loads them from user memory, single-buffer callers write one.
    Name (SKQV, Buffer (1024) {}) // Up to 64 iovecs per message
    Name (MSGF, Zero) // MSG_TRUNC (0x20) when the last MSGR dropped bytes
    Name (MSGN, Zero) // Ring bytes the last MSGR consumed (header included)
    Name (MSGP, Zero) // Sender pid of the last MSGR message
    Name (MSGL, Zero) // recvmsg's msg_controllen before SKRM fills it
    Name (SKCR, Buffer (32) {}) // Option value or SCM_CREDENTIALS message
    Name (SKCN, Buffer (8) {}) // Option length

    // Arg0's pid (the thread group's), zero for native tasks.
    Method (SKPD, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSPR, Ones)
        If (!Local0) { Return (Zero) }
        Return (XVWD (Local0 + PRID, Ones))
    }

    // After SKRM: append SCM_CREDENTIALS {MSGP, uid 0, gid 0} to the recvmsg
    // control buffer described by SKMH, or flag MSG_CTRUNC if it does not fit.
    Method (MSCR, 1, NotSerialized)
    {
        Local0 = XADR (SKMH)
        Local1 = XVWD (Local0 + 40, Ones) // Control bytes used so far
        If ((Local1 & 7) || MSGL < Local1 + 28)
        {
            XSTQ (Local0 + 48, XVWD (Local0 + 48, Ones) | 8)
            Return (Zero)
        }
        Local2 = XADR (SKCR)
        XSTQ (Local2, 28) // cmsg_len
        XSTQ (Local2 + 8, 0x200000001) // SOL_SOCKET, SCM_CREDENTIALS
        XSTQ (Local2 + 16, MSGP) // pid, uid 0
        XSTQ (Local2 + 24, Zero) // gid 0
        If (!UCOP (Arg0, XVWD (Local0 + 32, Ones) + Local1, Local2, 28)) { Return (Zero - 14) }
        Local1 += 28
        If (Local1 + 4 <= MSGL) { Local1 += 4 }
        XSTQ (Local0 + 40, Local1)
        Return (Zero)
    }

    // setsockopt (Arg2 Zero) or getsockopt on AF_UNIX endpoint Arg1; Arg3
    // level, Arg4 name, Arg5 value, Arg6 length (getsockopt: its address).
    Method (SKOP, 7, NotSerialized)
    {
        If (Arg3 != One) { Return (Zero - 92) } // ENOPROTOOPT
        Local2 = XADR (SKCR)
        If (!Arg2)
        {
            If ((Arg6 >> 31) || Arg6 < 4) { Return (Zero - 22) }
            XSTQ (Local2, Zero)
            If (!UCPY (Arg0, Local2, Arg5, 4)) { Return (Zero - 14) }
            If (Arg4 == 16) // SO_PASSCRED
            {
                Local0 = Zero
                If (ELWD (Local2, Zero, 4)) { Local0 = One }
                XSTQ (Arg1 + SKPC, Local0)
                Return (Zero)
            }
            // SO_REUSEADDR, SO_SNDBUF, SO_RCVBUF: the ring has a fixed size.
            If (Arg4 == 2 || Arg4 == 7 || Arg4 == 8) { Return (Zero) }
            Return (Zero - 92)
        }
        Local3 = XADR (SKCN)
        XSTQ (Local3, Zero)
        If (!UCPY (Arg0, Local3, Arg6, 4)) { Return (Zero - 14) }
        Local1 = ELWD (Local3, Zero, 4)
        If (Local1 >> 31) { Return (Zero - 22) }
        XSTQ (Local2, Zero)
        XSTQ (Local2 + 8, Zero)
        Local4 = 4
        If (Arg4 == 3) // SO_TYPE
        {
            Local0 = XVWD (Arg1 + SKTY, Ones)
            If (!Local0) { Local0 = One }
            XSTQ (Local2, Local0)
        }
        ElseIf (Arg4 == 7 || Arg4 == 8) { XSTQ (Local2, SKMS + One) } // SO_SNDBUF, SO_RCVBUF
        ElseIf (Arg4 == 16) { XSTQ (Local2, XVWD (Arg1 + SKPC, Ones)) } // SO_PASSCRED
        ElseIf (Arg4 == 17) // SO_PEERCRED: pid, uid 0, gid 0
        {
            Local0 = XVWD (Arg1 + SKPR, Ones)
            If (Local0) { XSTQ (Local2, XVWD (Local0 + SKOW, Ones)) }
            Local4 = 12
        }
        ElseIf (Arg4 == 30) // SO_ACCEPTCONN
        {
            If (XVWD (Arg1 + SKST, Ones) == One) { XSTQ (Local2, One) }
        }
        ElseIf (Arg4 == 39) { XSTQ (Local2, One) } // SO_DOMAIN: AF_UNIX
        ElseIf (Arg4 != 4 && Arg4 != 38) { Return (Zero - 92) } // SO_ERROR, SO_PROTOCOL: 0
        If (Local1 > Local4) { Local1 = Local4 }
        If (Local1 && !UCOP (Arg0, Arg5, Local2, Local1)) { Return (Zero - 14) }
        XSTQ (Local3, Local1)
        If (!UCOP (Arg0, Arg6, Local3, 4)) { Return (Zero - 14) }
        Return (Zero)
    }

    // Arg0 is an open description: is it a message socket?
    Method (MSGT, 1, NotSerialized)
    {
        If (!Arg0) { Return (Zero) }
        If (XVWD (Arg0, Ones) != XADR (SKND)) { Return (Zero) }
        If (XVWD (Arg0 + SKTY, Ones)) { Return (One) }
        Return (Zero)
    }

    // Load Arg2 user iovecs at Arg1 into SKQV; returns the count or an error.
    Method (MSGV, 3, NotSerialized)
    {
        If (Arg2 > 64) { Return (Zero - 90) } // EMSGSIZE
        If (!Arg2) { Return (Zero) }
        If (!URNG (Arg0, Arg1, Arg2 * 16, Zero) ||
            !UCPY (Arg0, XADR (SKQV), Arg1, Arg2 * 16)) { Return (Zero - 14) }
        Return (Arg2)
    }

    // Allocate endpoint Arg0's receive ring on first use; returns its address.
    Method (SKRA, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + SKRB, Ones)
        If (!Local0)
        {
            Local0 = WRIT
            If (XNXE ()) { Local0 |= NOEX }
            Local0 = VALL (SKMS + One, Local0)
            If (Local0) { XSTQ (Arg0 + SKRB, Local0) }
        }
        Return (Local0)
    }

    // Send the Arg2 segments in SKQV from endpoint Arg1 as one message.
    // Arg3: MSG_DONTWAIT 0x40, MSG_NOSIGNAL 0x4000. All or nothing: Ones
    // blocks until the whole message fits.
    Method (MSGS, 4, NotSerialized)
    {
        If (XVWD (Arg1 + SKST, Ones) != 2) { Return (Zero - 107) } // ENOTCONN
        Local1 = XVWD (Arg1 + SKPR, Ones)
        If (SKWX (Arg1))
        {
            If (!(Arg3 & 0x4000)) { SGQI (Arg0, 13, Zero, SGSN (Arg0)) }
            Return (Zero - 32) // EPIPE
        }
        Local0 = XADR (SKQV)
        Local2 = Zero // Total length
        Local3 = Zero
        While (Local3 < Arg2)
        {
            Local4 = XVWD (Local0 + Local3 * 16 + 8, Ones)
            If (Local4 > SKMS) { Return (Zero - 90) }
            Local2 += Local4
            Increment (Local3)
        }
        If (Local2 + 8 > SKMS) { Return (Zero - 90) } // EMSGSIZE
        Local5 = XVWD (Local1 + SKRT, Ones)
        Local4 = SKMS - ((Local5 - XVWD (Local1 + SKRH, Ones)) & SKMS) // Free bytes
        If (Local4 < Local2 + 8)
        {
            If ((Arg3 & 0x40) || XVWD (Arg1 + SKFL, Ones)) { Return (Zero - 11) }
            Return (Ones)
        }
        Local6 = SKRA (Local1)
        If (!Local6) { Return (Zero - 12) }
        Local7 = Local2 | (SKPD (Arg0) << 32)
        Local3 = Zero
        While (Local3 < 8)
        {
            XSTB (Local6 + ((Local5 + Local3) & SKMS), (Local7 >> (Local3 * 8)) & 0xFF)
            Increment (Local3)
        }
        XSTQ (Local1 + SKRT, (Local5 + 8) & SKMS)
        Local3 = Zero
        While (Local3 < Arg2)
        {
            Local4 = XVWD (Local0 + Local3 * 16 + 8, Ones)
            If (Local4)
            {
                Local7 = SKRW (Arg0, Arg1, XVWD (Local0 + Local3 * 16, Ones), Local4,
                    0x1001 | (Arg3 & 0x4000))
                If (Local7 != Local4)
                {
                    XSTQ (Local1 + SKRT, Local5) // Withdraw the partial message.
                    If (Local7 >= Zero - 4095 && Local7 != Ones) { Return (Local7) }
                    Return (Zero - 14)
                }
            }
            Increment (Local3)
        }
        SKCG (Local1)
        Return (Local2)
    }

    // Receive one message on endpoint Arg1 into the Arg2 segments in SKQV.
    // Arg3: MSG_PEEK 2, MSG_TRUNC 0x20 (return the full length), MSG_DONTWAIT
    // 0x40, 0x200 keeps the message's descriptor records for SKRM (otherwise
    // they are discarded). Bytes past the buffers are dropped; MSGF reports it.
    Method (MSGR, 4, NotSerialized)
    {
        MSGF = Zero
        MSGN = Zero
        If (XVWD (Arg1 + SKST, Ones) != 2) { Return (Zero - 107) }
        Local5 = XVWD (Arg1 + SKRH, Ones)
        If (Local5 == XVWD (Arg1 + SKRT, Ones))
        {
            If (SKEF (Arg1)) { Return (Zero) } // EOF
            If ((Arg3 & 0x40) || XVWD (Arg1 + SKFL, Ones)) { Return (Zero - 11) }
            Return (Ones)
        }
        Local6 = XVWD (Arg1 + SKRB, Ones)
        Local2 = Zero // Message length, then the sender's pid
        Local3 = Zero
        While (Local3 < 8)
        {
            Local2 |= XBYT (Local6 + ((Local5 + Local3) & SKMS)) << (Local3 * 8)
            Increment (Local3)
        }
        MSGP = Local2 >> 32
        Local2 &= 0xFFFFFFFF
        XSTQ (Arg1 + SKRH, (Local5 + 8) & SKMS)
        Local0 = XADR (SKQV)
        Local1 = Zero // Copied
        Local7 = Zero // First error
        Local3 = Zero
        While (Local3 < Arg2 && Local1 < Local2)
        {
            Local4 = XVWD (Local0 + Local3 * 16 + 8, Ones)
            If (Local4 > Local2 - Local1) { Local4 = Local2 - Local1 }
            If (Local4)
            {
                Local4 = SKRW (Arg0, Arg1, XVWD (Local0 + Local3 * 16, Ones), Local4, 0x1200)
                If (Local4 >= Zero - 4095)
                {
                    Local7 = Local4
                    Break
                }
                Local1 += Local4
            }
            Increment (Local3)
        }
        If (Arg3 & 2) { XSTQ (Arg1 + SKRH, Local5) } // MSG_PEEK
        Else
        {
            XSTQ (Arg1 + SKRH, (Local5 + 8 + Local2) & SKMS)
            MSGN = Local2 + 8
            If (!(Arg3 & 0x200)) { SKDR (Arg1, Local5, Local2 + 8) }
            SKCG (Arg1)
        }
        If (Local1 < Local2) { MSGF = 0x20 }
        If (Local7 && !Local1) { Return (Local7) }
        If (Arg3 & 0x20) { Return (Local2) }
        Return (Local1)
    }

    // Read or write a contiguous segment of the receive ring.
    Method (SKRW, 5, NotSerialized)
    {
        If (!Arg1) { Return (Zero - 9) } // Closed while blocked
        If (XVWD (Arg1, Ones) == XADR (EFND)) { Return (EFIO (Arg0, Arg1, Arg2, Arg3, Arg4 & One)) }
        If (!(Arg4 & 0x1000) && XVWD (Arg1 + SKTY, Ones)) // One message per call
        {
            XSTQ (XADR (SKQV), Arg2)
            XSTQ (XADR (SKQV) + 8, Arg3)
            If (Arg4 & One) { Return (MSGS (Arg0, Arg1, One, Arg4 & 0x4040)) }
            Return (MSGR (Arg0, Arg1, One, Arg4 & 0x262))
        }
        Local6 = XVWD (Arg1 + SKPI, Ones)
        If ((Arg4 & One) && Local6 == One) { Return (Zero - 9) }
        If (!(Arg4 & One) && Local6 == 2) { Return (Zero - 9) }
        If (XVWD (Arg1 + SKST, Ones) != 2) { Return (Zero - 107) }
        If (!Arg3) { Return (Zero) }
        Local0 = Arg1
        Local1 = XVWD (Arg1 + SKPR, Ones)
        Local2 = XVWD (Arg1 + STTY, Ones)
        If (Local2 == 2 && !(Arg4 & One))
        {
            Local3 = STBG (Arg0, Arg1)
            If (Local3) { Return (Local3) }
        }
        If (Arg4 & One)
        {
            If (SKWX (Arg1))
            {
                If (!(Arg4 & 0x4000)) { SGQI (Arg0, 13, Zero, SGSN (Arg0)) }
                Return (Zero - 32)
            }
            Local0 = Local1
            If (Local2 == One)
            {
                // The master side writes terminal input.
                Local3 = STIS (Arg0, Local1, Arg2, Arg3)
                If (!Local3) { Return (One) }
                Arg3 = Local3
            }
        }
        Local2 = XVWD (Local0 + SKRH, Ones)
        Local3 = XVWD (Local0 + SKRT, Ones)
        Local4 = (Local3 - Local2) & SKMS
        Local5 = Local2
        If (Arg4 & One)
        {
            Local4 = SKMS - Local4
            Local5 = Local3
        }
        If (!Local4)
        {
            If (!(Arg4 & One))
            {
                If (SKEF (Arg1)) { Return (Zero) } // EOF
            }
            If ((Arg4 & 0x40) || XVWD (Arg1 + SKFL, Ones)) { Return (Zero - 11) }
            Return (Ones)
        }
        If (Local4 > Arg3) { Local4 = Arg3 }
        Local7 = XVWD (Local0 + SKRB, Ones)
        If (!Local7)
        {
            // Only a writer reaches here with an empty ring.
            Local7 = WRIT
            If (XNXE ()) { Local7 |= NOEX }
            Local7 = VALL (SKMS + One, Local7)
            If (!Local7) { Return (Zero - 12) }
            XSTQ (Local0 + SKRB, Local7)
        }
        Local6 = SKMS + One - Local5
        If (Local6 > Local4) { Local6 = Local4 }
        If (Arg4 & One)
        {
            If (!URNG (Arg0, Arg2, Local4, Zero)) { Return (Zero - 14) }
            If (!UCPY (Arg0, Local7 + Local5, Arg2, Local6) ||
                !UCPY (Arg0, Local7, Arg2 + Local6, Local4 - Local6))
            {
                Return (Zero - 14)
            }
            XSTQ (Local0 + SKRT, (Local5 + Local4) & SKMS)
        }
        Else
        {
            If (!URNG (Arg0, Arg2, Local4, WRIT)) { Return (Zero - 14) }
            If (!UCOP (Arg0, Arg2, Local7 + Local5, Local6) ||
                !UCOP (Arg0, Arg2 + Local6, Local7, Local4 - Local6))
            {
                Return (Zero - 14)
            }
            XSTQ (Local0 + SKRH, (Local5 + Local4) & SKMS)
            If (!(Arg4 & 0x200)) { SKDR (Local0, Local5, Local4) }
        }
        SKCG (Local0)
        Return (Local4)
    }

    Method (SKRD, 1, NotSerialized)
    {
        Local1 = XVWD (Arg0 + SKPI, Ones)
        If (Local1 == One)
        {
            Local2 = Zero
            If (XVWD (Arg0 + SKRH, Ones) != XVWD (Arg0 + SKRT, Ones)) { Local2 = 0x41 }
            If (!XVWD (Arg0 + SKPR, Ones)) { Local2 |= 0x10 }
            Return (Local2)
        }
        If (Local1 == 2)
        {
            Local2 = XVWD (Arg0 + SKPR, Ones)
            If (!Local2) { Return (0x18) }
            If (((XVWD (Local2 + SKRT, Ones) - XVWD (Local2 + SKRH, Ones)) & SKMS) < SKMS)
            {
                Return (0x104)
            }
            Return (Zero)
        }
        Local0 = XVWD (Arg0 + SKST, Ones)
        If (Local0 == One)
        {
            If (XVWD (Arg0 + SKQH, Ones)) { Return (0x41) }
            Return (Zero)
        }
        If (!Local0) { Return (0x10) }
        Local1 = XVWD (Arg0 + SKPR, Ones)
        If (!Local1) { Return (0x51) } // POLLHUP and readable EOF
        Local2 = Zero
        If (XVWD (Arg0 + SKRH, Ones) != XVWD (Arg0 + SKRT, Ones)) { Local2 = 0x41 }
        If (SKEF (Arg0)) { Local2 |= 0x2041 } // POLLRDHUP: readable EOF
        If (SKWX (Arg0)) { Local2 |= 0x104 } // A write fails at once with EPIPE.
        ElseIf (((XVWD (Local1 + SKRT, Ones) - XVWD (Local1 + SKRH, Ones)) & SKMS) < SKMS)
        {
            Local2 |= 0x104
        }
        If ((Local2 & 0x2000) && (XVWD (Arg0 + SKSD, Ones) & 2)) { Local2 |= 0x10 } // Both directions shut
        Return (Local2)
    }

    // Reading connected endpoint Arg0 with an empty ring reports EOF: the
    // peer is gone or shut down writing, or Arg0 shut down reading.
    Method (SKEF, 1, NotSerialized)
    {
        If (XVWD (Arg0 + SKSD, Ones) & One) { Return (One) }
        Local0 = XVWD (Arg0 + SKPR, Ones)
        If (!Local0) { Return (One) }
        If (XVWD (Local0 + SKSD, Ones) & 2) { Return (One) }
        Return (Zero)
    }

    // Writing from connected endpoint Arg0 fails with EPIPE: the peer is gone
    // or shut down reading, or Arg0 shut down writing.
    Method (SKWX, 1, NotSerialized)
    {
        If (XVWD (Arg0 + SKSD, Ones) & 2) { Return (One) }
        Local0 = XVWD (Arg0 + SKPR, Ones)
        If (!Local0) { Return (One) }
        If (XVWD (Local0 + SKSD, Ones) & One) { Return (One) }
        Return (Zero)
    }

    // shutdown(Arg0, how Arg1) on an AF_UNIX endpoint. Like Linux, an
    // unconnected endpoint records it without an error.
    Method (SKSH, 2, NotSerialized)
    {
        If (Arg1 > 2) { Return (Zero - 22) }
        If (XVWD (Arg0 + SKPI, Ones)) { Return (Zero - 88) } // A pipe end
        XSTQ (Arg0 + SKSD, XVWD (Arg0 + SKSD, Ones) | (Arg1 + One))
        XWKA ()
        Return (Zero)
    }

    Method (SKFC, 3, NotSerialized)
    {
        If (Arg1 == 3) { Return (2 | XVWD (Arg0 + SKFL, Ones)) } // F_GETFL
        If (Arg1 == 4) // F_SETFL
        {
            XSTQ (Arg0 + SKFL, Arg2 & 0x800)
            XWKA ()
            Return (Zero)
        }
        Return (Zero - 22)
    }

    Name (SKMH, Buffer (56) {}) // Linux x86-64 struct msghdr
    Name (SKZE, Buffer (12) {}) // Zero ancillary length and message flags

    Method (SKRV, 5, NotSerialized)
    {
        If (Arg3 > 1024) { Return (Zero - 22) }
        Local7 = Arg1
        If (Arg4 & 0x100) { Local7 = UFDL (Arg0, Arg1) } // readv passes a descriptor
        If (MSGT (Local7)) // The whole vector is one message.
        {
            Local0 = MSGV (Arg0, Arg2, Arg3)
            If (Local0 >= Zero - 4095) { Return (Local0) }
            If (Arg4 & One) { Return (MSGS (Arg0, Local7, Local0, Arg4 & 0x4040)) }
            Return (MSGR (Arg0, Local7, Local0, Arg4 & 0x262))
        }
        If (!URNG (Arg0, Arg2, Arg3 * 16, Zero)) { Return (Zero - 14) }
        Local0 = XADR (WIOV)
        Local1 = Zero
        While (Arg3)
        {
            If (!UCPY (Arg0, Local0, Arg2, 16))
            {
                If (Local1) { Return (Local1) }
                Return (Zero - 14)
            }
            Local2 = XVWD (Local0 + 8, Ones)
            If (Local2)
            {
                If (Arg4 & 0x100)
                {
                    Local3 = SYFR (Arg0, Arg1, XVWD (Local0, Ones), Local2, Ones)
                }
                Else
                {
                    Local3 = SKRW (Arg0, Arg1, XVWD (Local0, Ones), Local2, Arg4)
                }
                If (Local3 >= Zero - 4095)
                {
                    If (Local1) { Return (Local1) }
                    Return (Local3)
                }
                Local1 += Local3
                If (Local3 < Local2) { Return (Local1) }
            }
            Arg2 += 16
            Decrement (Arg3)
        }
        Return (Local1)
    }

    // A rights record owns open-description references until received or
    // discarded. Its ring offset marks the first byte of the sendmsg.
    Method (SKAF, 1, NotSerialized)
    {
        Local0 = Arg0 + 24
        Local1 = Local0 + XVWD (Arg0 + 16, Ones) * 8
        While (Local0 < Local1)
        {
            FREL (XVWD (Local0, Ones))
            Local0 += 8
        }
        PDEL (Arg0 - HHDO)
    }

    Method (SKAX, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + SKAH, Ones)
        Local1 = XVWD (Local0, Ones)
        XSTQ (Arg0 + SKAH, Local1)
        If (!Local1) { XSTQ (Arg0 + SKAT, Zero) }
        Return (Local0)
    }

    Method (SKDR, 3, NotSerialized)
    {
        Local0 = XVWD (Arg0 + SKAH, Ones)
        While (Local0)
        {
            If (((XVWD (Local0 + 8, Ones) - Arg1) & SKMS) >= Arg2) { Break }
            SKAF (SKAX (Arg0))
            Local0 = XVWD (Arg0 + SKAH, Ones)
        }
    }

    Name (SKCM, Buffer (16) {}) // Linux x86-64 cmsghdr
    Name (SKDN, Buffer (8) {}) // A descriptor number in user ABI format

    Method (SKAR, 3, NotSerialized)
    {
        If (Arg2 < 16 || Arg2 > 1032) { Return (Zero - 22) }
        If (!URNG (Arg0, Arg1, Arg2, Zero) || !UCPY (Arg0, XADR (SKCM), Arg1, 16))
        {
            Return (Zero - 14)
        }
        Local0 = XVWD (XADR (SKCM), Ones)
        // An SCM_RIGHTS with no descriptors is accepted and carries nothing,
        // as on Linux (Rust's nix sends one for messages without handles).
        If (Local0 == 16 && XVWD (XADR (SKCM) + 8, Ones) == 0x100000001) { Return (Zero) }
        If (Local0 < 20 || Local0 > Arg2 || ((Local0 - 16) & 3) ||
            Arg2 > ((Local0 + 7) & ~7) ||
            XVWD (XADR (SKCM) + 8, Ones) != 0x100000001)
        {
            Return (Zero - 22)
        }
        Local0 = (Local0 - 16) / 4
        If (Local0 > 253) { Return (Zero - 22) }
        Local1 = PALC ()
        If (!Local1) { Return (Zero - 12) }
        Local1 += HHDO
        XSTQ (Local1, Zero)
        XSTQ (Local1 + 16, Zero)
        Local2 = Zero
        While (Local2 < Local0)
        {
            If (!UCPY (Arg0, XADR (SKDN), Arg1 + 16 + Local2 * 4, 4))
            {
                SKAF (Local1)
                Return (Zero - 14)
            }
            Local3 = UFDL (Arg0, ELWD (XADR (SKDN), Zero, 4))
            If (!Local3)
            {
                SKAF (Local1)
                Return (Zero - 9)
            }
            // Sockets may travel too (Firefox's crash helper passes its
            // connectors). Without cycle collection, a socket queued inside
            // its own peer's ring and never received leaks until reboot.
            XSTQ (Local3 + 16, XVWD (Local3 + 16, Ones) + One)
            XSTQ (Local1 + 24 + Local2 * 8, Local3)
            Increment (Local2)
            XSTQ (Local1 + 16, Local2)
        }
        Return (Local1)
    }

    Method (SKSM, 2, NotSerialized)
    {
        Local0 = SKFD (Arg0, XVWD (Arg1 + 8 * 8, Ones))
        If (Local0 >= Zero - 4095) { Return (Local0) }
        Local1 = XVWD (Arg1 + 12 * 8, Ones) & 0xFFFFFFFF
        If (Local1 & ~0x4040) { Return (Zero - 95) } // DONTWAIT, NOSIGNAL
        Local2 = XADR (SKMH)
        If (!UCPY (Arg0, Local2, XVWD (Arg1 + 9 * 8, Ones), 56)) { Return (Zero - 14) }
        If (XVWD (Local2, Ones)) { Return (Zero - 106) }
        Local3 = Zero
        Local4 = XVWD (Local0 + SKPR, Ones)
        If (XVWD (Local2 + 40, Ones) && Local4)
        {
            Local3 = SKAR (Arg0, XVWD (Local2 + 32, Ones), XVWD (Local2 + 40, Ones))
            If (Local3 >= Zero - 4095) { Return (Local3) }
            If (Local3) { XSTQ (Local3 + 8, XVWD (Local4 + SKRT, Ones)) }
        }
        Local5 = SKRV (Arg0, Local0, XVWD (Local2 + 16, Ones), XVWD (Local2 + 24, Ones),
            One | Local1)
        If (Local3)
        {
            If (!Local5 || Local5 >= Zero - 4095)
            {
                SKAF (Local3)
                If (!Local5) { Return (Zero - 22) }
            }
            Else
            {
                Local6 = XVWD (Local4 + SKAT, Ones)
                If (Local6) { XSTQ (Local6, Local3) }
                Else { XSTQ (Local4 + SKAH, Local3) }
                XSTQ (Local4 + SKAT, Local3)
            }
        }
        Return (Local5)
    }

    // Pack the consumed rights into one SOL_SOCKET/SCM_RIGHTS message.
    // Install only descriptors that fit in both the control buffer and table.
    Method (SKRM, 5, NotSerialized)
    {
        Local0 = XADR (SKMH)
        Local1 = XVWD (Local0 + 32, Ones)
        Local2 = XVWD (Local0 + 40, Ones)
        XSTQ (Local0 + 40, Zero)
        XSTQ (Local0 + 48, Zero)
        While (XVWD (Arg1 + SKAH, Ones))
        {
            Local3 = XVWD (Arg1 + SKAH, Ones)
            If (((XVWD (Local3 + 8, Ones) - Arg3) & SKMS) >= Arg4) { Break }
            SKAX (Arg1)
            Local4 = Zero
            While (Local4 < XVWD (Local3 + 16, Ones))
            {
                Local5 = XVWD (Local0 + 40, Ones)
                If (!Local5) { Local5 = 16 }
                If (Local2 < Local5 + 4)
                {
                    XSTQ (Local0 + 48, 8) // MSG_CTRUNC
                    Break
                }
                Local6 = XVWD (Local3 + 24 + Local4 * 8, Ones)
                Local7 = FINS (Arg0, Local6, Arg2)
                If (Local7 >= Zero - 4095)
                {
                    XSTQ (Local0 + 48, 8)
                    Break
                }
                XSTQ (Local6 + 16, XVWD (Local6 + 16, Ones) + One)
                XSTQ (XADR (SKDN), Local7)
                UCOP (Arg0, Local1 + Local5, XADR (SKDN), 4)
                XSTQ (Local0 + 40, Local5 + 4)
                Increment (Local4)
            }
            SKAF (Local3)
        }
        Local3 = XVWD (Local0 + 40, Ones)
        If (Local3)
        {
            XSTQ (XADR (SKCM), Local3)
            XSTQ (XADR (SKCM) + 8, 0x100000001)
            UCOP (Arg0, Local1, XADR (SKCM), 16)
            Local4 = (Local3 + 7) & ~7
            If (Local4 <= Local2) { XSTQ (Local0 + 40, Local4) }
        }
    }

    Method (SKRC, 2, NotSerialized)
    {
        Local0 = SKFD (Arg0, XVWD (Arg1 + 8 * 8, Ones))
        If (Local0 >= Zero - 4095) { Return (Local0) }
        Local1 = XVWD (Arg1 + 9 * 8, Ones)
        Local2 = XVWD (Arg1 + 12 * 8, Ones)
        If (XVWD (Arg1 + 14 * 8, Ones) == 45) // recvfrom
        {
            Local3 = XVWD (Arg1 + 5 * 8, Ones) & 0xFFFFFFFF
            Local4 = ~0x40
            If (XVWD (Local0 + SKTY, Ones)) { Local4 = ~0x62 } // PEEK, TRUNC on messages
            If ((Local3 & Local4) || XVWD (Arg1 + 7 * 8, Ones)) { Return (Zero - 95) }
            Return (SKRW (Arg0, Local0, Local1, Local2, Local3))
        }

        // recvmsg on a byte stream or a message socket.
        Local2 &= 0xFFFFFFFF
        Local6 = XVWD (Local0 + SKTY, Ones)
        Local4 = ~0x40000040
        If (Local6) { Local4 = ~0x40000062 } // MSG_PEEK, MSG_TRUNC
        If (Local2 & Local4) { Return (Zero - 95) }
        Local3 = XADR (SKMH)
        If (!URNG (Arg0, Local1, 56, WRIT) || !UCPY (Arg0, Local3, Local1, 56))
        {
            Return (Zero - 14)
        }
        Local5 = XVWD (Local3 + 40, Ones)
        If (Local5 && !URNG (Arg0, XVWD (Local3 + 32, Ones), Local5, WRIT))
        {
            Return (Zero - 14)
        }
        Local5 = XVWD (Local0 + SKRH, Ones)
        Local4 = SKRV (Arg0, Local0, XVWD (Local3 + 16, Ones), XVWD (Local3 + 24, Ones),
            0x200 | (Local2 & 0x62))
        If (Local4 >= Zero - 4095) { Return (Local4) }
        If (!Local6) { SKRM (Arg0, Local0, (Local2 >> 11) & 0x80000, Local5, Local4) }
        Else
        {
            Local7 = MSGF
            If (Local2 & 2) // A peek leaves the descriptors queued.
            {
                XSTQ (Local3 + 40, Zero)
                XSTQ (Local3 + 48, Zero)
            }
            Else
            {
                MSGL = XVWD (Local3 + 40, Ones)
                SKRM (Arg0, Local0, (Local2 >> 11) & 0x80000, Local5, MSGN)
                If (XVWD (Local0 + SKPC, Ones) && MSGN) { MSCR (Arg0) }
            }
            XSTQ (Local3 + 48, XVWD (Local3 + 48, Ones) | Local7)
        }
        If (!UCOP (Arg0, Local1 + 8, XADR (SKZE), 4) ||
            !UCOP (Arg0, Local1 + 40, Local3 + 40, 12)) { Return (Zero - 14) }
        Return (Local4)
    }

    Method (SKIO, 2, NotSerialized)
    {
        Local0 = XVWD (Arg1 + 14 * 8, Ones) // syscall number
        Local1 = XVWD (Arg1 + 8 * 8, Ones)
        Local2 = XVWD (Arg1 + 9 * 8, Ones)
        Local3 = XVWD (Arg1 + 12 * 8, Ones)
        If (INFD (Arg0, Local1)) { Return (INIO (Arg0, Arg1)) }
        If (Local0 == 43 || Local0 == 288)
        {
            Local4 = Zero
            If (Local0 == 288) { Local4 = XVWD (Arg1 + 5 * 8, Ones) & 0xFFFFFFFF }
            Return (SKAC (Arg0, Local1, Local2, Local3, Local4))
        }
        If (Local0 == 19)
        {
            Return (SKRV (Arg0, Local1 & 0xFFFFFFFF, Local2, Local3 & 0xFFFFFFFF, 0x100))
        }
        If (Local0 == 20)
        {
            Return (SYWV (Arg0, Local1 & 0xFFFFFFFF, Local2, Local3 & 0xFFFFFFFF))
        }
        If (Local0 == 46) { Return (SKSM (Arg0, Arg1)) }
        If (Local0 == 44) // sendto on a connected stream
        {
            Local4 = SKFD (Arg0, Local1)
            If (Local4 >= Zero - 4095) { Return (Local4) }
            Local5 = XVWD (Arg1 + 5 * 8, Ones) & 0xFFFFFFFF
            If (Local5 & ~0x4040) { Return (Zero - 95) } // DONTWAIT, NOSIGNAL
            If (XVWD (Arg1 + 7 * 8, Ones)) { Return (Zero - 106) } // EISCONN
            Return (SKRW (Arg0, Local4, Local2, Local3, One | Local5))
        }
        If (Local0 == 45 || Local0 == 47) { Return (SKRC (Arg0, Arg1)) }
        Return (SKRW (Arg0, UFDL (Arg0, Local1 & 0xFFFFFFFF), Local2, Local3, Local0))
    }

    // Retry the socket I/O waiters whose signature meets Arg0.
    Method (SKWK, 1, NotSerialized)
    {
        Local0 = Zero
        Local1 = SKWH
        While (Local1)
        {
            Local2 = XVWD (Local1, Ones)
            If (!(XVWD (Local1 + TSSD, Ones) & Arg0))
            {
                Local0 = Local1
                Local1 = Local2
                Continue
            }
            Local3 = XVWD (Local1 + TSFR, Ones)
            Local4 = SKIO (Local1, Local3)
            If (Local4 != Ones)
            {
                If (Local0) { XSTQ (Local0, Local2) }
                Else { SKWH = Local2 }
                XSTQ (Local3 + 14 * 8, Local4)
                SQAP (Local1)
            }
            Else { Local0 = Local1 }
            Local1 = Local2
        }
    }

    // Retried I/O can change more objects, so loop until nothing is marked,
    // then recheck the poll and epoll waiters against everything marked.
    Method (SKNT, 0, NotSerialized)
    {
        If (XWKP () & One)
        {
            Local3 = XTSC ()
            Local0 = Zero // An untracked change: recheck everyone
            Local1 = Zero // Objects marked by SKCG
            While (XWKP () & One)
            {
                Local2 = XWKT (One)
                If (XWKT (Zero))
                {
                    Local0 = One
                    Local2 = Ones
                }
                Local1 |= Local2
                SKWK (Local2)
            }
            PWAK (Local0, Local1)
            Increment (SKNP)
            SKNC += XTSC () - Local3
        }
    }

    // Put the tasks this CPU queued with XWKQ on the run queue.
    Method (WKFL, 0, NotSerialized)
    {
        While (One)
        {
            Local0 = XWKD ()
            If (!Local0) { Break }
            SQAP (Local0)
        }
    }

    Method (SKBK, 1, NotSerialized)
    {
        XSTQ (Arg0 + TSSD, SKWD (Arg0))
        XSTQ (Arg0, SKWH)
        SKWH = Arg0
    }

    Name (RLBV, Buffer (16) {})

    Name (PCNB, Buffer (16) {})

    // prctl(Arg1, Arg2): the options Firefox and GLib use. Unknown ones stay
    // ENOSYS so the syscall gap logger reports them (Linux says EINVAL).
    Method (SYPC, 3, NotSerialized)
    {
        Arg1 &= 0xFFFFFFFF
        If (Arg1 == 15) { Return (Zero) } // PR_SET_NAME: thread names are not kept yet (K1)
        If (Arg1 == 16) // PR_GET_NAME: the process name
        {
            Local0 = XADR (PCNB)
            XSTQ (Local0, Zero)
            XSTQ (Local0 + 8, Zero)
            Local1 = XVWD (Arg0 + TSPR, Ones)
            If (Local1) { XMOV (Local0, Local1 + PRNM, 15) }
            If (!UCOP (Arg0, Arg2, Local0, 16)) { Return (Zero - 14) }
            Return (Zero)
        }
        If (Arg1 == 2) // PR_GET_PDEATHSIG
        {
            XSTQ (XADR (PCNB), Zero)
            If (!UCOP (Arg0, Arg2, XADR (PCNB), 4)) { Return (Zero - 14) }
            Return (Zero)
        }
        If (Arg1 == 3) { Return (One) } // PR_GET_DUMPABLE
        // PR_SET_PDEATHSIG (not delivered), PR_SET_DUMPABLE, PR_SET_NO_NEW_PRIVS
        // (nothing is setuid), PR_SET_PTRACER (no Yama; there is no ptrace).
        If (Arg1 == One || Arg1 == 4 || Arg1 == 38 || Arg1 == 0x59616D61) { Return (Zero) }
        If (Arg1 == 21 || Arg1 == 39) { Return (Zero) } // PR_GET_SECCOMP, PR_GET_NO_NEW_PRIVS
        // PR_SET_SECCOMP and PR_SET_VMA: as on a kernel built without them.
        If (Arg1 == 22 || Arg1 == 0x53564D41) { Return (Zero - 22) }
        Return (Zero - 38)
    }

    // Report the fixed stack and descriptor limits to libc. The kernel
    // enforces no others: RLIMIT_CORE, NICE and RTPRIO read 0, the rest
    // RLIM_INFINITY (SpiderMonkey reads RLIMIT_AS while starting up).
    Method (SYRL, 3, NotSerialized)
    {
        If (Arg1 == 3) { Local1 = USSZ } // RLIMIT_STACK
        ElseIf (Arg1 == 7) { Local1 = FDLM } // RLIMIT_NOFILE
        ElseIf (Arg1 == 4 || Arg1 == 13 || Arg1 == 14) { Local1 = Zero }
        ElseIf (Arg1 <= 15) { Local1 = Ones }
        Else { Return (Zero - 22) }
        Local0 = XADR (RLBV)
        XSTQ (Local0, Local1)
        XSTQ (Local0 + 8, Local1)
        If (Arg2 && !UCOP (Arg0, Arg2, Local0, 16)) { Return (Zero - 14) }
        Return (Zero)
    }

    Method (SGAC, 5, NotSerialized)
    {
        If (Arg4 != 8 || !Arg1 || Arg1 > 64) { Return (Zero - 22) }
        Local0 = TGRL (Arg0) + TSAC + (Arg1 - One) * 32
        Local1 = XADR (SGBF)
        If (Arg2)
        {
            If (Arg1 == 9 || Arg1 == 19) { Return (Zero - 22) }
            If (!UCPY (Arg0, Local1, Arg2, 32)) { Return (Zero - 14) }
            If (XVWD (Local1, Ones) > One)
            {
                Local2 = XVWD (Local1 + 8, Ones)
                                If (!(Local2 & 0x04000000) || !XVWD (Local1 + 16, Ones))
                {
                    Return (Zero - 22) // SA_RESTORER and its address are required.
                }
            }
            XSTQ (Local1 + 24, XVWD (Local1 + 24, Ones) & ~SGUM)
        }
        If (Arg3 && !UCOP (Arg0, Arg3, Local0, 32)) { Return (Zero - 14) }
        If (Arg2)
        {
            XMOV (Local0, Local1, 32)
            Local2 = One << (Arg1 - One)
            If (SGIG (Arg0, Arg1))
            {
                XSTQ (Arg0 + TSPE, XVWD (Arg0 + TSPE, Ones) & ~Local2)
            }
        }
        Return (Zero)
    }

    // Install the temporary signal mask whose user address is Arg1 (Arg2 is
    // sigsetsize) until SGDL or a signal frame restores the caller's mask.
    // Return zero, or an errno; EINTR when a signal it unblocks is pending.
    Method (SGTM, 3, NotSerialized)
    {
        If (Arg2 != 8) { Return (Zero - 22) }
        If (!UCPY (Arg0, XADR (SGBF), Arg1, 8)) { Return (Zero - 14) }
        If (!XVWD (Arg0 + TSSF, Ones))
        {
            XSTQ (Arg0 + TSSM, XVWD (Arg0 + TSMA, Ones))
            XSTQ (Arg0 + TSSF, One)
        }
        XSTQ (Arg0 + TSMA, XVWD (XADR (SGBF), Ones) & ~SGUM)
        If (SGPN (Arg0)) { Return (Zero - 4) }
        Return (Zero)
    }

    // The mask a signal frame saves: the caller's while a temporary one is set.
    Method (SGOM, 1, NotSerialized)
    {
        If (XVWD (Arg0 + TSSF, Ones)) { Return (XVWD (Arg0 + TSSM, Ones)) }
        Return (XVWD (Arg0 + TSMA, Ones))
    }

    Method (SGMS, 5, NotSerialized)
    {
        If (Arg4 != 8 || (Arg2 && Arg1 > 2)) { Return (Zero - 22) }
        Local0 = XADR (SGBF)
        Local1 = XVWD (Arg0 + TSMA, Ones)
        If (Arg2)
        {
            If (!UCPY (Arg0, Local0, Arg2, 8)) { Return (Zero - 14) }
            Local2 = XVWD (Local0, Ones)
            If (!Arg1) { Local2 |= Local1 }
            ElseIf (Arg1 == One) { Local2 = Local1 & ~Local2 }
        }
        If (Arg3 && !UCOP (Arg0, Arg3, Arg0 + TSMA, 8)) { Return (Zero - 14) }
        If (Arg2) { XSTQ (Arg0 + TSMA, Local2 & ~SGUM) }
        Return (Zero)
    }

    Method (SGIG, 2, NotSerialized)
    {
        Local0 = XVWD (TGRL (Arg0) + TSAC + (Arg1 - One) * 32, Ones)
        Return (Local0 == One || (!Local0 &&
            (Arg1 == 17 || Arg1 == 18 || Arg1 == 23 || Arg1 == 28)))
    }

    Method (SGQU, 2, NotSerialized)
    {
        SGQI (Arg0, Arg1, 0x80, Zero) // SI_KERNEL
    }

    // Queue a signal with its siginfo. Arg2 holds si_code in the low half and
    // the int at offset 24 in the high half; Arg3 is the word at offset 16.
    // A standard signal that is already pending keeps its first siginfo.
    Method (SGQI, 4, NotSerialized)
    {
        // Sending SIGCONT or SIGKILL continues a stopped process, even when
        // SIGCONT is ignored; sending a stop signal discards a pending SIGCONT.
        Local3 = XVWD (Arg0 + TSPR, Ones)
        If (Local3)
        {
            If (Arg1 == 18 || Arg1 == 9) { JCCN (Local3) }
            ElseIf (Arg1 >= 19 && Arg1 <= 22)
            {
                XSTQ (Arg0 + TSPE, XVWD (Arg0 + TSPE, Ones) & ~0x20000)
            }
        }
        If (SGIG (Arg0, Arg1)) { Return () }
        Local0 = One << (Arg1 - One)
        Local1 = XVWD (Arg0 + TSPE, Ones)
        If (Local1 & Local0) { Return () }
        Local2 = Arg0 + TSSI + (Arg1 - One) * 16
        XSTQ (Local2, Arg2)
        XSTQ (Local2 + 8, Arg3)
        XSTQ (Arg0 + TSPE, Local1 | Local0)
    }

    // si_pid and si_uid of the process sending a signal.
    Method (SGSN, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSPR, Ones)
        If (!Local0) { Return (Zero) }
        Return (XVWD (Local0 + PRID, Ones) & 0xFFFFFFFF)
    }

    Method (SGPN, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSPE, Ones) & ~XVWD (Arg0 + TSMA, Ones)
        // SIGKILL always takes precedence.
        If (Local0 & 0x100) { Return (0x100) }
        Return (Local0)
    }

    // Remove a task from a blocking queue without changing the runnable queue.
    Method (SGDQ, 2, NotSerialized)
    {
        Local0 = Zero
        If (!Arg1) { Local1 = KRHD }
        ElseIf (Arg1 == One) { Local1 = SLHD }
        ElseIf (Arg1 == 2) { Local1 = PLHD }
        ElseIf (Arg1 == 3) { Local1 = SKWH }
        ElseIf (Arg1 == 5) { Local1 = DKWH }
        Else { Local1 = FXHD }
        While (Local1)
        {
            Local2 = XVWD (Local1, Ones)
            If (Local1 == Arg0)
            {
                If (Local0) { XSTQ (Local0, Local2) }
                ElseIf (!Arg1) { KRHD = Local2 }
                ElseIf (Arg1 == One) { SLHD = Local2 }
                ElseIf (Arg1 == 2) { PLHD = Local2 }
                ElseIf (Arg1 == 3) { SKWH = Local2 }
                ElseIf (Arg1 == 5) { DKWH = Local2 }
                Else { FXHD = Local2 }
                If (KRTL == Arg0) { KRTL = Local0 }
                Return (One)
            }
            Local0 = Local1
            Local1 = Local2
        }
        Return (Zero)
    }

    // Interrupt a blocked syscall with EINTR. Reads, socket waits, futex
    // waits and wait4 remember their syscall number so that an SA_RESTART
    // handler restarts them; sleeps and polls always fail, as on Linux.
    Method (SGWK, 1, NotSerialized)
    {
        // A disk wait already backed up over its syscall, so it restarts
        // after the handler, as Linux restarts uninterruptible waits.
        If (SGDQ (Arg0, 5))
        {
            XSTQ (Arg0 + TSDW, Zero)
            SQAP (Arg0)
            Return ()
        }
        Local0 = XVWD (Arg0 + TSPR, Ones)
        Local1 = XVWD (Local0 + PRWT, Ones) == Arg0
        Local2 = One
        If (Local1) { XSTQ (Local0 + PRWT, Zero) }
        ElseIf (SGDQ (Arg0, Zero)) {}
        ElseIf (SGDQ (Arg0, 3)) {}
        ElseIf (SGDQ (Arg0, 4)) {}
        ElseIf (SGDQ (Arg0, One))
        {
            Local2 = Zero
            SLRM (Arg0)
        }
        ElseIf (SGDQ (Arg0, 2)) { Local2 = Zero }
        Else { Return () }
        Local3 = XVWD (Arg0 + TSFR, Ones)
        XSTQ (Arg0 + TSOR, Zero)
        Local4 = XVWD (Arg0 + TSNP, Ones)
        If (Local4)
        {
            // A stream send or MSG_WAITALL receive returns what it moved.
            XSTQ (Arg0 + TSNP, Zero)
            XSTQ (Local3 + 14 * 8, Local4)
            SQAP (Arg0)
            Return ()
        }
        If (Local2) { XSTQ (Arg0 + TSOR, XVWD (Local3 + 14 * 8, Ones) + One) }
        XSTQ (Local3 + 14 * 8, Zero - 4)
        SQAP (Arg0)
    }

    // kill: a PID, the caller's group (0), every process but init and the
    // caller (-1), or a group (below -1).
    Method (SGKL, 3, NotSerialized)
    {
        If (Arg2 > 64) { Return (Zero - 22) }
        Local2 = XVWD (Arg0 + TSPR, Ones)
        If (!Arg1) { Return (SGPG (Arg0, XVWD (Local2 + PRPG, Ones), Arg2, Zero, SGSN (Arg0))) }
        If (Arg1 == 0xFFFFFFFF)
        {
            Local0 = PRHD
            Local1 = Zero
            While (Local0)
            {
                If (Local0 != Local2 && XVWD (Local0 + PRID, Ones) != One &&
                    XVWD (Local0 + PRTK, Ones))
                {
                    Local1 = One
                    SGPR (Arg0, Local0, Arg2, Zero, SGSN (Arg0))
                }
                Local0 = XVWD (Local0, Ones)
            }
            If (!Local1) { Return (Zero - 3) }
            Return (Zero)
        }
        If (Arg1 > 0x7FFFFFFF)
        {
            Return (SGPG (Arg0, 0x100000000 - Arg1, Arg2, Zero, SGSN (Arg0)))
        }
        Local0 = PRHD
        While (Local0)
        {
            If (XVWD (Local0 + PRID, Ones) == Arg1)
            {
                SGPR (Arg0, Local0, Arg2, Zero, SGSN (Arg0)) // SI_USER
                Return (Zero)
            }
            Local0 = XVWD (Local0, Ones)
        }
        Return (Zero - 3)
    }

    // Return a signal number if dispatch should terminate the process.
    // A temporary mask that no signal frame took over ends here.
    Method (SGDL, 2, NotSerialized)
    {
        Local0 = SGDI (Arg0, Arg1)
        If (XVWD (Arg0 + TSSF, Ones))
        {
            XSTQ (Arg0 + TSMA, XVWD (Arg0 + TSSM, Ones))
            XSTQ (Arg0 + TSSF, Zero)
        }
        Return (Local0)
    }

    Method (SGDI, 2, NotSerialized)
    {
        Local7 = XVWD (Arg0 + TSOR, Ones)
        XSTQ (Arg0 + TSOR, Zero)
        Local0 = SGPN (Arg0)
        If (!Local0) { Return (Zero) }
        // Fault signals go first so their frame describes the faulting code.
        If (Local0 & SGSY) { Local0 &= SGSY }
        Local1 = One
        While (!(Local0 & One))
        {
            Local0 >>= One
            Increment (Local1)
        }
        Local2 = One << (Local1 - One)
        XSTQ (Arg0 + TSPE, XVWD (Arg0 + TSPE, Ones) & ~Local2)
        If (SGIG (Arg0, Local1)) { Return (Zero) }
        Local3 = TGRL (Arg0) + TSAC + (Local1 - One) * 32
        If (!XVWD (Local3, Ones))
        {
            If (Local1 < 19 || Local1 > 22) { Return (Local1) }
            // Default stop. Terminal stops are discarded in an orphaned group.
            If (Local1 != 19)
            {
                Local4 = XVWD (Arg0 + TSPR, Ones)
                If (JCOR (XVWD (Local4 + PRPG, Ones), XVWD (Local4 + PRSI, Ones))) { Return (Zero) }
            }
            // An interrupted call restarts after SIGCONT, as Linux's
            // ERESTARTSYS without a handler.
            If (Local7 && XVWD (Arg1 + 14 * 8, Ones) == Zero - 4)
            {
                XSTQ (Arg1 + 14 * 8, Local7 - One)
                XSTQ (Arg1 + 15 * 8, XVWD (Arg1 + 15 * 8, Ones) - 2)
            }
            Return (0x100 | Local1)
        }
        // SA_RESTART: back up over the two-byte syscall instruction.
        If (Local7 && (XVWD (Local3 + 8, Ones) & 0x10000000) &&
            XVWD (Arg1 + 14 * 8, Ones) == Zero - 4)
        {
            XSTQ (Arg1 + 14 * 8, Local7 - One)
            XSTQ (Arg1 + 15 * 8, XVWD (Arg1 + 15 * 8, Ones) - 2)
        }
        If (!SGFR (Arg0, Arg1, Local1, Local3)) { Return (11) }
        Return (Zero)
    }

    Name (SGXL, 32) // Handled int3/ud2 exceptions still to log
    Name (SGXF, Zero)
    // Turn the user exception saved below frame Arg1 into a forced signal,
    // as Linux does: if it is blocked or ignored, it is unblocked and its
    // default action applies.
    Method (SGFT, 2, NotSerialized)
    {
        Local0 = XVWD (Arg1 - 24, Ones) & 0xFF
        Local1 = XVWD (Arg1 - 16, Ones)
        Local2 = XVWD (Arg1 - 8, Ones)
        Local3 = XVWD (Arg1 + 15 * 8, Ones)
        XSTQ (Arg0 + TSTE, Local0)
        XSTQ (Arg0 + TSTE + 8, Local1)
        Local4 = 11 // SIGSEGV with SI_KERNEL and no address unless set below
        Local5 = 0x80
        Local6 = Zero
        If (Local0 == 14)
        {
            XSTQ (Arg0 + TSTE + 16, Local2)
            // SEGV_ACCERR inside a mapping, SEGV_MAPERR outside one.
            Local5 = One
            If ((Local1 & One) || UREC (Arg0, Local2)) { Local5 = 2 }
            Local6 = Local2
        }
        ElseIf (!Local0)
        {
            Local4 = 8 // SIGFPE, FPE_INTDIV
            Local5 = One
            Local6 = Local3
        }
        ElseIf (Local0 == 6)
        {
            Local4 = 4 // SIGILL, ILL_ILLOPN
            Local5 = 2
            Local6 = Local3
        }
        ElseIf (Local0 == 16 || Local0 == 19)
        {
            Local4 = 8
            Local5 = SGFE (Arg0, Local0)
            Local6 = Local3
        }
        ElseIf (Local0 == One || Local0 == 3) { Local4 = 5 } // SIGTRAP
        ElseIf (Local0 == 11 || Local0 == 12 || Local0 == 17)
        {
            Local4 = 7 // SIGBUS
            If (Local0 == 17) { Local5 = One } // BUS_ADRALN
        }
        Local7 = TGRL (Arg0) + TSAC + (Local4 - One) * 32
        If (XVWD (Local7, Ones) == One ||
            (XVWD (Arg0 + TSMA, Ones) & (One << (Local4 - One))))
        {
            XSTQ (Local7, Zero)
            XSTQ (Arg0 + TSMA, XVWD (Arg0 + TSMA, Ones) & ~(One << (Local4 - One)))
        }
        // int3 and ud2 are deliberate crashes (Chromium's IMMEDIATE_CRASH);
        // log their RIP even when a crash reporter handles the signal.
        SGXF = !XVWD (Local7, Ones)
        If (!SGXF && (Local0 == 3 || Local0 == 6) && SGXL)
        {
            Decrement (SGXL)
            SGXF = One
        }
        If (SGXF)
        {
            PNUM ("Userspace exception vector=0x", Local0)
            PNUM (" RIP=0x", Local3)
            If (Local0 == 14) { PNUM (" address=0x", Local2) }
            PUTS ("")
            UXCR (Arg0, Local3)
        }
        Local7 = Arg0 + TSSI + (Local4 - One) * 16
        XSTQ (Local7, Local5)
        XSTQ (Local7 + 8, Local6)
        XSTQ (Arg0 + TSPE, XVWD (Arg0 + TSPE, Ones) | (One << (Local4 - One)))
    }

    // After an unhandled user exception, print the mapping that holds RIP
    // Arg1 and the code bytes there. File mappings keep no file name, so
    // scripts/find-crash-code.py finds the library from these bytes.
    Method (UXCR, 2, NotSerialized)
    {
        // TEMP churn debug: thread, registers and the code before RIP.
        PNUM ("  tid=0x", XVWD (Arg0 + TSTD, Ones))
        PUTS ("")
        Local2 = XVWD (Arg0 + TSFR, Ones)
        Local3 = Zero
        While (Local3 < 20)
        {
            PNUM ("  f=0x", XVWD (Local2 + Local3 * 8, Ones))
            Local3++
        }
        PUTS ("")
        Local0 = UREC (Arg0, Arg1)
        If (!Local0) { Return () }
        NSYP ("  pre=")
        Local1 = Arg1 - 48
        While (Local1 < Arg1)
        {
            Local3 = UPHY (Arg0, Local1, Zero)
            If (Local3)
            {
                Local3 = XBYT (Local3)
                SPUT (DerefOf (Index (HEXD, Local3 >> 4)))
                SPUT (DerefOf (Index (HEXD, Local3 & 15)))
            }
            Local1++
        }
        PUTS ("")
        PNUM ("  range=0x", XVWD (Local0 + 8, Ones))
        PNUM (" end=0x", XVWD (Local0 + 16, Ones))
        PUTS ("")
        NSYP ("  code=")
        Local1 = Arg1
        While (Local1 < Arg1 + 32)
        {
            Local2 = UPHY (Arg0, Local1, Zero)
            If (!Local2) { Break }
            Local2 = XBYT (Local2)
            SPUT (DerefOf (Index (HEXD, Local2 >> 4)))
            SPUT (DerefOf (Index (HEXD, Local2 & 15)))
            Increment (Local1)
        }
        PUTS ("")
    }

    // si_code for an x87 (#MF) or SIMD (#XM) floating-point exception: the
    // first unmasked flag in the order Linux checks them.
    Method (SGFE, 2, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSFX, Ones)
        If (Arg1 == 16) { Local1 = (Local0 >> 16) & ~Local0 }
        Else
        {
            Local0 = XVWD (Arg0 + TSFX + 24, Ones)
            Local1 = Local0 & ~(Local0 >> 7)
        }
        If (Local1 & One) { Return (7) } // FPE_FLTINV
        If (Local1 & 4) { Return (3) } // FPE_FLTDIV
        If (Local1 & 8) { Return (4) } // FPE_FLTOVF
        If (Local1 & 0x12) { Return (5) } // FPE_FLTUND
        If (Local1 & 0x20) { Return (6) } // FPE_FLTRES
        Return (Zero)
    }

    // Size the user extended state image once: the XSAVE size for XCR0, or
    // the 512-byte FXSAVE image.
    Method (SGXI, 0, NotSerialized)
    {
        If (SGXS) { Return () }
        If (XCPD (One, 2) & 0x04000000)
        {
            SGXS = XCPD (0x0D, One)
            // The boot code falls back to x87 and SSE when the full state
            // does not fit the task's page, which is the 576-byte size.
            SGXM = XCPD (0x0D, Zero) & 0xE7
            If (SGXS == 576) { SGXM = 3 }
        }
        Else { SGXS = 512 }
    }

    // Build a Linux rt_sigframe for signal Arg2 with sigaction Arg3 on the
    // user stack of frame Arg1, then enter the handler. Below the AMD64 red
    // zone sit the 64-byte aligned extended state, then the frame with the
    // restorer address on top, aligned as if the handler had been called:
    //   +0 pretcode, +8 ucontext (+48 sigcontext, +304 uc_sigmask),
    //   +312 siginfo.
    Method (SGFR, 4, NotSerialized)
    {
        SGXI ()
        Local2 = XADR (SGFB)
        XMOV (Local2, XADR (EXZR), 440)
        Local0 = SGSP (Arg0, XVWD (Arg1 + 18 * 8, Ones), XVWD (Arg3 + 8, Ones), Local2 + 8)
        Local0 = (Local0 - SGXS) & ~63
        Local1 = ((Local0 - 440) & ~15) - 8
        XSTQ (Local2, XVWD (Arg3 + 16, Ones))
        Local3 = Zero
        While (Local3 < 18)
        {
            XSTQ (Local2 + 48 + Local3 * 8,
                XVWD (Arg1 + DerefOf (Index (SGGR, Local3)) * 8, Ones))
            Increment (Local3)
        }
        XSTQ (Local2 + 48 + 18 * 8, (XVWD (Arg1 + 16 * 8, Ones) & 0xFFFF) |
            ((XVWD (Arg1 + 19 * 8, Ones) & 0xFFFF) << 48)) // CS and SS
        Local4 = XVWD (Arg0 + TSMA, Ones)
        XSTQ (Local2 + 48 + 19 * 8, XVWD (Arg0 + TSTE + 8, Ones)) // err
        XSTQ (Local2 + 48 + 20 * 8, XVWD (Arg0 + TSTE, Ones)) // trapno
        XSTQ (Local2 + 48 + 21 * 8, SGOM (Arg0)) // oldmask
        XSTQ (Local2 + 48 + 22 * 8, XVWD (Arg0 + TSTE + 16, Ones)) // cr2
        XSTQ (Local2 + 48 + 23 * 8, Local0) // fpstate
        XSTQ (Local2 + 304, SGOM (Arg0))
        Local5 = Arg0 + TSSI + (Arg2 - One) * 16
        Local6 = XVWD (Local5, Ones)
        XSTQ (Local2 + 312, Arg2)
        XSTQ (Local2 + 320, Local6 & 0xFFFFFFFF)
        XSTQ (Local2 + 328, XVWD (Local5 + 8, Ones))
        XSTQ (Local2 + 336, Local6 >> 32)
        If (!UCOP (Arg0, Local0, Arg0 + TSFX, SGXS)) { Return (Zero) }
        If (!UCOP (Arg0, Local1, Local2, 440)) { Return (Zero) }

        XSTQ (Arg1 + 8 * 8, Arg2)
        XSTQ (Arg1 + 9 * 8, Local1 + 312)
        XSTQ (Arg1 + 12 * 8, Local1 + 8)
        XSTQ (Arg1 + 14 * 8, Zero)
        XSTQ (Arg1 + 15 * 8, XVWD (Arg3, Ones))
        XSTQ (Arg1 + 17 * 8, XVWD (Arg1 + 17 * 8, Ones) & ~0x10500) // RF, DF, TF
        XSTQ (Arg1 + 18 * 8, Local1)
        Local7 = XVWD (Arg3 + 8, Ones)
        If (!(Local7 & 0x40000000)) { Local4 |= One << (Arg2 - One) } // SA_NODEFER
        XSTQ (Arg0 + TSMA, (Local4 | XVWD (Arg3 + 24, Ones)) & ~SGUM)
        XSTQ (Arg0 + TSSF, Zero) // sigreturn restores the caller's mask.
        If (Local7 & 0x80000000) { XMOV (Arg3, XADR (EXZR), 32) } // SA_RESETHAND
        SGFI (Arg0, Arg0 + TSFX)
        Return (One)
    }

    // Pick the stack for a signal frame: the top of the alternate stack for
    // an SA_ONSTACK handler (flags Arg2) not already running on it, else
    // below the red zone of user stack pointer Arg1. Records uc_stack in the
    // ucontext Arg3, then applies SS_AUTODISARM.
    Method (SGSP, 4, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSAS, Ones)
        Local1 = XVWD (Arg0 + TSAS + 8, Ones)
        XSTQ (Arg3 + 16, Local0)
        XSTQ (Arg3 + 24, SGFL (Arg0, Arg1))
        XSTQ (Arg3 + 32, Local1)
        Local2 = Arg1 - 128
        If ((Arg2 & 0x08000000) && Local1 && !SGON (Arg0, Arg1)) { Local2 = Local0 + Local1 }
        If (XVWD (Arg0 + TSAS + 16, Ones)) { XMOV (Arg0 + TSAS, XADR (EXZR), 24) }
        Return (Local2)
    }

    // Whether user stack pointer Arg1 is on the alternate stack.
    Method (SGON, 2, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSAS, Ones)
        Local1 = XVWD (Arg0 + TSAS + 8, Ones)
        Return (Local1 && Arg1 > Local0 && Arg1 - Local0 <= Local1)
    }

    // stack_t.ss_flags for stack pointer Arg1.
    Method (SGFL, 2, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSAS + 16, Ones)
        If (!XVWD (Arg0 + TSAS + 8, Ones)) { Return (Local0 | 2) } // SS_DISABLE
        If (SGON (Arg0, Arg1)) { Return (Local0 | One) } // SS_ONSTACK
        Return (Local0)
    }

    // Install the stack_t at kernel address Arg1 while the user stack
    // pointer is Arg2.
    Method (SGAS, 3, NotSerialized)
    {
        If (SGON (Arg0, Arg2)) { Return (Zero - 1) } // EPERM
        Local0 = XVWD (Arg1 + 8, Ones) & 0xFFFFFFFF
        Local1 = Local0 & ~0x80000000 // SS_AUTODISARM
        If (Local1 == 2)
        {
            XMOV (Arg0 + TSAS, XADR (EXZR), 24)
            Return (Zero)
        }
        If (Local1 && Local1 != One) { Return (Zero - 22) }
        Local2 = XVWD (Arg1 + 16, Ones)
        If (Local2 < 2048) { Return (Zero - 12) } // MINSIGSTKSZ
        XSTQ (Arg0 + TSAS, XVWD (Arg1, Ones))
        XSTQ (Arg0 + TSAS + 8, Local2)
        XSTQ (Arg0 + TSAS + 16, Local0 & 0x80000000)
        Return (Zero)
    }

    // sigaltstack (ss, old_ss)
    Method (SYAS, 2, NotSerialized)
    {
        Local0 = XVWD (Arg1 + 8 * 8, Ones)
        Local1 = XVWD (Arg1 + 9 * 8, Ones)
        Local2 = XVWD (Arg1 + 18 * 8, Ones)
        Local3 = XADR (SGAO)
        XSTQ (Local3, XVWD (Arg0 + TSAS, Ones))
        XSTQ (Local3 + 8, SGFL (Arg0, Local2))
        XSTQ (Local3 + 16, XVWD (Arg0 + TSAS + 8, Ones))
        If (Local0)
        {
            Local4 = XADR (SGAB)
            If (!UCPY (Arg0, Local4, Local0, 24)) { Return (Zero - 14) }
            Local5 = SGAS (Arg0, Local4, Local2)
            If (Local5) { Return (Local5) }
        }
        If (Local1 && !UCOP (Arg0, Local1, Local3, 24)) { Return (Zero - 14) }
        Return (Zero)
    }

    // Reset an extended state image to its initial values.
    Method (SGFI, 2, NotSerialized)
    {
        XCLR (Arg1)
        XSTQ (Arg1, 0x037F) // x87 control word
        XSTQ (Arg1 + 24, 0x1F80) // MXCSR
    }

    // rt_sigreturn: the restorer has popped pretcode, so RSP points at the
    // ucontext. Registers, extended state and the mask come from userspace;
    // CS, SS and the privileged RFLAGS bits stay as they are.
    Method (SGRT, 2, NotSerialized)
    {
        SGXI ()
        Local0 = XVWD (Arg1 + 18 * 8, Ones)
        Local2 = XADR (SGFB)
        If (!UCPY (Arg0, Local2, Local0, 304))
        {
            PREX (Arg0, 11, One)
            Return (2)
        }
        Local1 = XVWD (Local2 + 40 + 23 * 8, Ones)
        If (Local1)
        {
            Local3 = Arg0 + TSSX
            If (!UCPY (Arg0, Local3, Local1, SGXS))
            {
                PREX (Arg0, 11, One)
                Return (2)
            }
            // Reserved MXCSR bits and unknown XSAVE header bits would fault
            // in the kernel's restore.
            Local4 = XVWD (Arg0 + TSFX + 28, Ones) & 0xFFFFFFFF
            If (!Local4) { Local4 = 0xFFBF }
            Local5 = XVWD (Local3 + 24, Ones)
            XSTQ (Local3 + 24, (Local5 & 0xFFFFFFFF00000000) | (Local5 & Local4))
            If (SGXM)
            {
                XSTQ (Local3 + 512, XVWD (Local3 + 512, Ones) & SGXM)
                XMOV (Local3 + 520, XADR (EXZR), 56)
            }
            XMOV (Arg0 + TSFX, Local3, SGXS)
        }
        Else { SGFI (Arg0, Arg0 + TSFX) }
        Local3 = Zero
        While (Local3 < 17)
        {
            XSTQ (Arg1 + DerefOf (Index (SGGR, Local3)) * 8,
                XVWD (Local2 + 40 + Local3 * 8, Ones))
            Increment (Local3)
        }
        Local4 = XVWD (Local2 + 40 + 17 * 8, Ones)
        XSTQ (Arg1 + 17 * 8, (XVWD (Arg1 + 17 * 8, Ones) & ~0x40CD5) | (Local4 & 0x40CD5) | 0x202)
        XSTQ (Arg0 + TSMA, XVWD (Local2 + 296, Ones) & ~SGUM)
        // Like Linux, apply uc_stack unless returning onto the alternate stack.
        SGAS (Arg0, Local2 + 16, XVWD (Arg1 + 18 * 8, Ones))
        Return (One)
    }

    // Queue SIGALRM and advance periodic timers from their original deadline.
    Method (ITWK, 0, NotSerialized)
    {
        If (ITNX == Ones) { Return () }
        Local0 = MNOW ()
        If (Local0 < ITNX) { Return () }
        ITNX = Ones
        Local1 = PRHD
        While (Local1)
        {
            Local2 = TGLV (XVWD (Local1 + PRTK, Ones))
            Local3 = XVWD (Local1 + PRIT, Ones)
            If (Local2 && Local3)
            {
                If (Local3 <= Local0)
                {
                    Local4 = XVWD (Local1 + PRIR, Ones)
                    Local5 = Zero
                    If (Local4) { Local5 = Local0 + Local4 - ((Local0 - Local3) % Local4) }
                    Local3 = Local5
                    XSTQ (Local1 + PRIT, Local3)
                    SGQU (Local2, 14)
                    If (SGPN (Local2)) { SGWK (Local2) }
                }
                If (Local3 && Local3 < ITNX) { ITNX = Local3 }
            }
            Local1 = XVWD (Local1, Ones)
        }
    }

    Method (ITNS, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0, Ones)
        Local1 = XVWD (Arg0 + 8, Ones)
        If (Local0 > 0x7FFFFFFFFFFFFFFF / 1000000000 || Local1 >= 1000000)
        {
            Return (Ones)
        }
        Return (Local0 * 1000000000 + Local1 * 1000)
    }

    Method (ITTV, 2, NotSerialized)
    {
        Local0 = (Arg1 + 999) / 1000
        XSTQ (Arg0, Local0 / 1000000)
        XSTQ (Arg0 + 8, Local0 % 1000000)
    }

    // getitimer and setitimer support ITIMER_REAL.
    Method (SYIT, 5, NotSerialized)
    {
        If (Arg1) { Return (Zero - 22) }
        Local0 = XVWD (Arg0 + TSPR, Ones)
        Local1 = Zero
        Local2 = Zero
        If (Arg4 && Arg2)
        {
            If (!UCPY (Arg0, XADR (ITBF), Arg2, 32)) { Return (Zero - 14) }
            Local1 = ITNS (XADR (ITBF))
            Local2 = ITNS (XADR (ITBF) + 16)
            If (Local1 == Ones || Local2 == Ones) { Return (Zero - 22) }
        }
        Local3 = MNOW ()
        If (Arg3 || !Arg4)
        {
            Local4 = XVWD (Local0 + PRIT, Ones)
            Local5 = Zero
            If (Local4 > Local3) { Local5 = Local4 - Local3 }
            ITTV (XADR (ITBF), XVWD (Local0 + PRIR, Ones))
            ITTV (XADR (ITBF) + 16, Local5)
            If (!UCOP (Arg0, Arg3, XADR (ITBF), 32)) { Return (Zero - 14) }
        }
        If (Arg4)
        {
            If (Local2)
            {
                Local2 += Local3
                If (Local2 < ITNX) { ITNX = Local2 }
            }
            XSTQ (Local0 + PRIT, Local2)
            XSTQ (Local0 + PRIR, Local1)
        }
        Return (Zero)
    }

    Name (FXHD, Zero) // Tasks waiting in futex, in FIFO order

    // A futex key is the direct-map address of the aligned 32-bit word, so
    // shared mappings match across processes.
    Method (FXKY, 2, NotSerialized)
    {
        If ((Arg1 & 3) || Arg1 >= USTP) { Return (Zero) }
        Return (UPHY (Arg0, Arg1, Zero))
    }

    Method (FXRD, 1, NotSerialized)
    {
        Return (XBYT (Arg0) | (XBYT (Arg0 + One) << 8) |
            (XBYT (Arg0 + 2) << 16) | (XBYT (Arg0 + 3) << 24))
    }

    // Wake up to Arg1 waiters on key Arg0 with a zero result.
    Method (FXWK, 2, NotSerialized)
    {
        Local0 = Zero
        Local1 = FXHD
        Local2 = Zero
        While (Local1 && Local2 < Arg1)
        {
            Local3 = XVWD (Local1, Ones)
            If (XVWD (Local1 + TSFK, Ones) == Arg0)
            {
                If (Local0) { XSTQ (Local0, Local3) }
                Else { FXHD = Local3 }
                XSTQ (XVWD (Local1 + TSFR, Ones) + 14 * 8, Zero)
                SQAP (Local1)
                Increment (Local2)
            }
            Else { Local0 = Local1 }
            Local1 = Local3
        }
        Return (Local2)
    }

    // Move up to Arg2 waiters from key Arg0 to key Arg1.
    Method (FXRQ, 3, NotSerialized)
    {
        Local0 = FXHD
        Local1 = Zero
        While (Local0 && Local1 < Arg2)
        {
            If (XVWD (Local0 + TSFK, Ones) == Arg0)
            {
                XSTQ (Local0 + TSFK, Arg1)
                Increment (Local1)
            }
            Local0 = XVWD (Local0, Ones)
        }
        Return (Local1)
    }

    // Expire futex timeouts on the BSP tick.
    Method (FXTO, 0, NotSerialized)
    {
        If (!FXHD) { Return () }
        Local0 = Zero
        Local1 = FXHD
        Local5 = MNOW ()
        While (Local1)
        {
            Local2 = XVWD (Local1, Ones)
            If (Local5 >= XVWD (Local1 + TSDL, Ones))
            {
                If (Local0) { XSTQ (Local0, Local2) }
                Else { FXHD = Local2 }
                XSTQ (XVWD (Local1 + TSFR, Ones) + 14 * 8, Zero - 110) // ETIMEDOUT
                SQAP (Local1)
            }
            Else { Local0 = Local1 }
            Local1 = Local2
        }
    }

    // Return Ones when the caller blocked. Arg3 is a monotonic deadline in
    // ns, or Ones for none.
    Method (FXWT, 4, NotSerialized)
    {
        If (FXRD (Arg1) != (Arg2 & 0xFFFFFFFF)) { Return (Zero - 11) } // EAGAIN
        If (Arg3 <= MNOW ()) { Return (Zero - 110) }
        XSTQ (Arg0 + TSFK, Arg1)
        XSTQ (Arg0 + TSDL, Arg3)
        XSTQ (Arg0, Zero)
        If (!FXHD) { FXHD = Arg0 }
        Else
        {
            Local0 = FXHD
            While (XVWD (Local0, Ones)) { Local0 = XVWD (Local0, Ones) }
            XSTQ (Local0, Arg0)
        }
        Return (Ones)
    }

    Method (SYFX, 2, NotSerialized)
    {
        Local0 = XVWD (Arg1 + 9 * 8, Ones) & 0xFFFFFFFF
        Local1 = Local0 & ~0x180 // FUTEX_PRIVATE_FLAG | FUTEX_CLOCK_REALTIME
        Local2 = FXKY (Arg0, XVWD (Arg1 + 8 * 8, Ones))
        If (!Local2) { Return (Zero - 14) }
        Local3 = XVWD (Arg1 + 12 * 8, Ones) & 0xFFFFFFFF
        Local4 = XVWD (Arg1 + 5 * 8, Ones)
        If (Local1 == Zero || Local1 == 9) // FUTEX_WAIT, FUTEX_WAIT_BITSET
        {
            If (Local1 == 9 && !(XVWD (Arg1 + 6 * 8, Ones) & 0xFFFFFFFF)) { Return (Zero - 22) }
            Local5 = Ones
            If (Local4)
            {
                If (!UCPY (Arg0, XADR (TMVL), Local4, 16)) { Return (Zero - 14) }
                Local6 = XVWD (XADR (TMVL), Ones)
                Local7 = XVWD (XADR (TMVL) + 8, Ones)
                If (Local6 > 0x7FFFFFFFFFFFFFFF / 1000000000 || Local7 >= 1000000000)
                {
                    Return (Zero - 22)
                }
                Local5 = Local6 * 1000000000 + Local7
                If (Local1 == Zero) { Local5 += MNOW () } // Relative timeout
                ElseIf (Local0 & 0x100) // Absolute CLOCK_REALTIME
                {
                    Local6 = SYTM ()
                    If (Local6 == Ones) { Return (Zero - 22) }
                    Local6 *= 1000000000
                    If (Local5 > Local6) { Local5 = MNOW () + Local5 - Local6 }
                    Else { Local5 = Zero }
                }
            }
            Return (FXWT (Arg0, Local2, Local3, Local5))
        }
        If (Local1 == One || Local1 == 10) { Return (FXWK (Local2, Local3)) }
        If (Local1 == 3 || Local1 == 4) // FUTEX_REQUEUE, FUTEX_CMP_REQUEUE
        {
            Local5 = FXKY (Arg0, XVWD (Arg1 + 7 * 8, Ones))
            If (!Local5) { Return (Zero - 14) }
            If (Local1 == 4 && FXRD (Local2) != (XVWD (Arg1 + 6 * 8, Ones) & 0xFFFFFFFF))
            {
                Return (Zero - 11)
            }
            Local6 = FXWK (Local2, Local3)
            Local7 = FXRQ (Local2, Local5, Local4 & 0x7FFFFFFF)
            If (Local1 == 4) { Local6 += Local7 }
            Return (Local6)
        }
        Return (Zero - 38)
    }

    // pthread_create: a task sharing the leader's address space, descriptors
    // and signal actions, with its own registers, TLS, signal mask and TID.
    Method (SYTC, 3, NotSerialized)
    {
        If (PNID > 0x7FFFFFFF) { Return (Zero - 11) }
        Local0 = STAL ()
        If (!Local0) { Return (Zero - 11) }
        Local2 = TGRL (Arg0)
        Local1 = Local0 + TSIZ - 20 * 8
        XMOV (Local1, Arg1, 20 * 8)
        XSTQ (Local1 + 14 * 8, Zero) // Child's syscall result
        Local3 = XVWD (Arg1 + 9 * 8, Ones)
        If (Local3) { XSTQ (Local1 + 18 * 8, Local3) }
        XSTQ (Local0 + TSFR, Local1)
        XMOV (Local0 + TSFX, Arg0 + TSFX, PGSZ)
        XSTQ (Local0 + TSCR, XVWD (Arg0 + TSCR, Ones))
        XSTQ (Local0 + TSPR, XVWD (Arg0 + TSPR, Ones))
        XSTQ (Local0 + TSPH, XVWD (Arg0 + TSPH, Ones))
        XSTQ (Local0 + TSPN, XVWD (Arg0 + TSPN, Ones))
        XSTQ (Local0 + TSMA, XVWD (Arg0 + TSMA, Ones))
        XSTQ (Local0 + TSFS, XVWD (Arg0 + TSFS, Ones))
        XSTQ (Local0 + TSGS, XVWD (Arg0 + TSGS, Ones))
        If (Arg2 & 0x80000) { XSTQ (Local0 + TSFS, XVWD (Arg1 + 7 * 8, Ones)) } // CLONE_SETTLS
        If (Arg2 & 0x200000) { XSTQ (Local0 + TSCT, XVWD (Arg1 + 5 * 8, Ones)) } // CLONE_CHILD_CLEARTID
        Local4 = PNID
        WVAL = Local4
        If (((Arg2 & 0x100000) && !UCOP (Arg0, XVWD (Arg1 + 12 * 8, Ones), XADR (WSTA), 4)) ||
            ((Arg2 & 0x1000000) && !UCOP (Arg0, XVWD (Arg1 + 5 * 8, Ones), XADR (WSTA), 4)))
        {
            VUNM (Local0, TSIZ)
            Return (Zero - 14)
        }
        Increment (PNID)
        XSTQ (Local0 + TSTD, Local4)
        XSTQ (Local0 + TSGL, Local2)
        XSTQ (Local0 + TSTN, XVWD (Local2 + TSTN, Ones))
        XSTQ (Local2 + TSTN, Local0)
        SQAP (Local0)
        Return (Local4)
    }

    // Find a live task by thread ID.
    Method (TFND, 1, NotSerialized)
    {
        Local0 = PRHD
        While (Local0)
        {
            Local1 = XVWD (Local0 + PRTK, Ones)
            If (Local1)
            {
                If (XVWD (Local0 + PRID, Ones) == Arg0) { Return (TGLV (Local1)) }
                Local2 = XVWD (Local1 + TSTN, Ones)
                While (Local2)
                {
                    If (XVWD (Local2 + TSTD, Ones) == Arg0) { Return (Local2) }
                    Local2 = XVWD (Local2 + TSTN, Ones)
                }
            }
            Local0 = XVWD (Local0, Ones)
        }
        Return (Zero)
    }

    // tkill and tgkill. Arg3 is the required thread group ID, or Ones.
    Method (SGTK, 4, NotSerialized)
    {
        If (Arg2 > 64 || !Arg1 || Arg1 > 0x7FFFFFFF) { Return (Zero - 22) }
        Local0 = TFND (Arg1)
        If (!Local0) { Return (Zero - 3) }
        If (Arg3 != Ones && XVWD (XVWD (Local0 + TSPR, Ones) + PRID, Ones) != Arg3)
        {
            Return (Zero - 3)
        }
        If (Arg2)
        {
            SGQI (Local0, Arg2, 0xFFFFFFFA, SGSN (Arg0)) // SI_TKILL
            If (Local0 != Arg0 && SGPN (Local0)) { SGWK (Local0) }
        }
        Return (Zero)
    }

    // rt_sigqueueinfo (Arg2 Ones) and rt_tgsigqueueinfo: queue signal Arg3
    // with the caller's siginfo at Arg4 for thread Arg1 of thread group Arg2.
    // Like Linux, only a process signalling itself may forge a non-negative
    // si_code or SI_TKILL; crashpad re-raises crash signals this way.
    Name (SGQB, Buffer (32) {})
    Method (SGTQ, 5, NotSerialized)
    {
        If (Arg3 > 64 || !Arg1 || Arg1 > 0x7FFFFFFF) { Return (Zero - 22) }
        If (!UCPY (Arg0, XADR (SGQB), Arg4, 32)) { Return (Zero - 14) }
        Local0 = TFND (Arg1)
        If (!Local0) { Return (Zero - 3) }
        Local1 = XVWD (XVWD (Local0 + TSPR, Ones) + PRID, Ones)
        If (Arg2 != Ones && Local1 != Arg2) { Return (Zero - 3) }
        Local2 = XVWD (XADR (SGQB) + 8, Ones) & 0xFFFFFFFF // si_code
        If (Local1 != (XVWD (XVWD (Arg0 + TSPR, Ones) + PRID, Ones)))
        {
            If (!(Local2 & 0x80000000) || Local2 == 0xFFFFFFFA) { Return (Zero - 1) }
        }
        If (Arg3)
        {
            SGQI (Local0, Arg3, Local2 | ((XVWD (XADR (SGQB) + 24, Ones) & 0xFFFFFFFF) << 32),
                XVWD (XADR (SGQB) + 16, Ones))
            If (Local0 != Arg0 && SGPN (Local0)) { SGWK (Local0) }
        }
        Return (Zero)
    }

    // Syscall gap logger (FIREFOX_PORT.md P1). Every unsupported syscall,
    // or rejected ioctl/fcntl/prctl/socket/sockopt sub-code, is printed to
    // the serial port once per (process name, number, sub-code). Set NSYL to
    // Zero to silence it.
    Name (NSYL, One)
    // Diagnostics: with NSYV One, log every failing syscall (except EAGAIN,
    // EINTR, ETIMEDOUT, EINPROGRESS) once per (process, number, second
    // argument, errno), not only unsupported ones.
    Name (NSYV, Zero)
    Name (NSYT, Buffer (8192) {}) // 1024 hashed keys, open addressing

    Method (NSYD, 1, NotSerialized)
    {
        Local0 = One
        While (Arg0 / Local0 >= 10) { Local0 *= 10 }
        While (Local0)
        {
            SPUT (0x30 + (Arg0 / Local0) % 10)
            Local0 /= 10
        }
    }

    Method (NSYP, 1, NotSerialized)
    {
        Local0 = Zero
        While (Local0 < SizeOf (Arg0))
        {
            SPUT (DerefOf (Index (Arg0, Local0)))
            Increment (Local0)
        }
    }

    // The user path argument of syscall Arg1 (frame Arg0), or Zero.
    Method (NSYA, 2, NotSerialized)
    {
        // open, stat, lstat, access, chdir, mkdir, rmdir, unlink, readlink, execve
        If (Arg1 == 2 || Arg1 == 4 || Arg1 == 6 || Arg1 == 21 || Arg1 == 80 || Arg1 == 83 ||
            Arg1 == 84 || Arg1 == 87 || Arg1 == 89 || Arg1 == 59)
        {
            Return (XVWD (Arg0 + 8 * 8, Ones))
        }
        // openat, mkdirat, newfstatat, unlinkat, readlinkat, faccessat, statx, faccessat2
        If (Arg1 == 257 || Arg1 == 258 || Arg1 == 262 || Arg1 == 263 || Arg1 == 267 ||
            Arg1 == 269 || Arg1 == 332 || Arg1 == 439 || Arg1 == 280 || Arg1 == 261)
        {
            Return (XVWD (Arg0 + 9 * 8, Ones))
        }
        Return (Zero)
    }

    // Hash (Arg2 Zero) or print up to 120 bytes of task Arg0's string at Arg1.
    Method (NSYU, 3, NotSerialized)
    {
        Local0 = 0xCBF29CE484222325
        Local1 = Zero
        While (Local1 < 120)
        {
            Local2 = UPHY (Arg0, Arg1 + Local1, Zero)
            If (!Local2) { Break }
            Local2 = XBYT (Local2)
            If (!Local2) { Break }
            If (Arg2) { SPUT (Local2) }
            Local0 = (Local0 ^ Local2) * 0x100000001B3
            Increment (Local1)
        }
        Return (Local0)
    }

    // Arg0 task, Arg1 register frame, Arg2 syscall number, Arg3 result.
    Method (NSYC, 4, NotSerialized)
    {
        Local7 = Zero - Arg3
        Local4 = Zero
        If (NSYV) // Every error; the sub-code is the second argument.
        {
            // EAGAIN, EINTR, ETIMEDOUT and EINPROGRESS are routine.
            If (Local7 == 11 || Local7 == 4 || Local7 == 110 || Local7 == 115) { Return (Zero) }
            Local4 = XVWD (Arg1 + 9 * 8, Ones)
        }
        Else
        {
            If (Local7 == 38)
            {
                If (Arg2 == 157) { Local4 = XVWD (Arg1 + 8 * 8, Ones) } // prctl option
                ElseIf (Arg2 == 16 || Arg2 == 72) // ioctl request, fcntl command
                {
                    Local4 = XVWD (Arg1 + 9 * 8, Ones) & 0xFFFFFFFF
                }
                ElseIf (Arg2 == 54 || Arg2 == 55) // setsockopt, getsockopt: level, name
                {
                    Local4 = ((XVWD (Arg1 + 9 * 8, Ones) & 0xFFFFFFFF) << 32) |
                        (XVWD (Arg1 + 12 * 8, Ones) & 0xFFFFFFFF)
                }
            }
            ElseIf (Arg2 == 16 || Arg2 == 72) // ioctl, fcntl
            {
                If (Local7 != 25 && Local7 != 22) { Return (Zero) }
                Local4 = XVWD (Arg1 + 9 * 8, Ones) & 0xFFFFFFFF
            }
            ElseIf (Arg2 == 41 || Arg2 == 53) // socket, socketpair
            {
                If (Local7 < 93 || Local7 > 97)
                {
                    If (Local7 != 22) { Return (Zero) }
                }
                Local4 = ((XVWD (Arg1 + 8 * 8, Ones) & 0xFFFFFFFF) << 32) |
                    (XVWD (Arg1 + 9 * 8, Ones) & 0xFFFFFFFF)
            }
            ElseIf (Arg2 == 54 || Arg2 == 55) // setsockopt, getsockopt
            {
                If (Local7 != 92) { Return (Zero) }
                Local4 = ((XVWD (Arg1 + 9 * 8, Ones) & 0xFFFFFFFF) << 32) |
                    (XVWD (Arg1 + 12 * 8, Ones) & 0xFFFFFFFF)
            }
            Else { Return (Zero) }
        }

        Local5 = XVWD (Arg0 + TSPR, Ones)
        Local0 = (Arg2 << 1) ^ 0x9E3779B97F4A7C15 ^ Local4 ^ (Local7 << 52)
        If (Local5)
        {
            Local1 = Zero
            While (Local1 < 16)
            {
                Local2 = XBYT (Local5 + PRNM + Local1)
                If (!Local2) { Break }
                Local0 = ((Local0 << 7) | (Local0 >> 57)) ^ Local2
                Increment (Local1)
            }
        }
        Local0 = ((Local0 << 13) | (Local0 >> 51)) ^ Local4 ^ (Arg2 << 40)
        If (NSYV)
        {
            Local1 = NSYA (Arg1, Arg2)
            If (Local1) { Local0 ^= NSYU (Arg0, Local1, Zero) }
        }
        If (!Local0) { Local0 = One }

        Local6 = XADR (NSYT)
        Local1 = (Local0 ^ (Local0 >> 20)) & 1023
        Local2 = Zero
        // At most 32 probes: once the table fills, a full scan per failing
        // syscall (under the scheduler lock) would cost 1024 iterations.
        While (Local2 < 32)
        {
            Local3 = XVWD (Local6 + Local1 * 8, Ones)
            If (Local3 == Local0) { Return (Zero) }
            If (!Local3)
            {
                XSTQ (Local6 + Local1 * 8, Local0)
                Break
            }
            Local1 = (Local1 + 1) & 1023
            Increment (Local2)
        }
        If (Local2 >= 32) { Return (Zero) } // Table crowded: stop logging new keys

        NSYP ("nosys: ")
        If (Local5)
        {
            Local1 = Zero
            While (Local1 < 16)
            {
                Local2 = XBYT (Local5 + PRNM + Local1)
                If (!Local2) { Break }
                SPUT (Local2)
                Increment (Local1)
            }
            NSYP (" pid=")
            NSYD (XVWD (Local5 + PRID, Ones))
        }
        Else { NSYP ("<kernel>") }
        NSYP (" nr=")
        NSYD (Arg2)
        If (Local4 || Arg2 == 16 || Arg2 == 72) // ioctl/fcntl print 0 too
        {
            NSYP (" sub=0x")
            Local1 = 64
            While (Local1)
            {
                Local1 -= 4
                If ((Local4 >> Local1) || !Local1)
                {
                    SPUT (DerefOf (Index (HEXD, (Local4 >> Local1) & 0xF)))
                }
            }
        }
        If (NSYV)
        {
            Local1 = NSYA (Arg1, Arg2)
            If (Local1)
            {
                NSYP (" path=")
                NSYU (Arg0, Local1, One)
            }
        }
        NSYP (" err=")
        NSYD (Local7)
        SPUT (0x0D)
        SPUT (0x0A)
        Return (One)
    }

    // read, pread64 and mmap without MAP_FIXED may defer disk reads: they
    // have no side effects before the data is resident, so when EXRD
    // reports a pending read the call parks and later runs again.
    Method (SYSC, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSFR, Ones)
        Local1 = XVWD (Local0 + 14 * 8, Ones)
        Local2 = (Local1 == Zero || Local1 == 17)
        If (Local1 == 9) { Local2 = !(XVWD (Local0 + 5 * 8, Ones) & 0x100010) }
        If (!Local2) { Return (SYSD (Arg0)) }
        DKAS = One
        DKPD = Zero
        Local3 = SYSD (Arg0)
        DKAS = Zero
        If (DKPD)
        {
            DKPD = Zero
            If (Local3 == One)
            {
                DKPK (Arg0, Local0, Local1, Zero)
                Return (Zero)
            }
        }
        Return (Local3)
    }

    Method (SYSD, 1, NotSerialized)
    {
        Local0 = XVWD (Arg0 + TSFR, Ones)
        Local1 = XVWD (Local0 + 14 * 8, Ones) // RAX
        Local2 = XVWD (Local0 + 8 * 8, Ones)  // RDI
        If (Local1 == 60 || Local1 == 231)
        {
            Local3 = Local2 & 0xFF
            Local6 = XVWD (XVWD (Arg0 + TSPR, Ones) + PRID, Ones)
            Local4 = TGOT (Arg0)
            PREX (Arg0, Local3 << 8, Local1 == 231)
            If (Local6 == UPID && !Local4)
            {
                Local4 = Zero
                While (Local4 < 63)
                {
                    Local5 = XBYT (UPNM + Local4)
                    If (!Local5) { Break }
                    PUTC (Local5)
                    Increment (Local4)
                }
                PNUM (" exited status=0x", Local3)
                PUTS ("")
            }
            Return (2) // Task freed by PREX
        }
        Local3 = Zero - 38 // ENOSYS
        If (!Local1)
        {
            Local3 = SYRD (Arg0, Local0)
            If (Local3 == Ones)
            {
                If ((Local2 & 0xFFFFFFFF) || UFDL (Arg0, Zero)) { SKBK (Arg0) }
                Else { KBLK (Arg0) }
                Return (Zero)
            }
        }
        ElseIf (Local1 == One)
        {
            Local3 = SYWR (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones))
            If (Local3 == Ones)
            {
                SKBK (Arg0)
                Return (Zero)
            }
        }
        ElseIf (Local1 == 2) // open
        {
            Local3 = SYOP (Arg0, 0xFFFFFF9C, Local2, XVWD (Local0 + 9 * 8, Ones), XVWD (Local0 + 12 * 8, Ones))
        }
        ElseIf (Local1 == 22) // pipe
        {
            Local3 = SYPI (Arg0, Local0, Local2, Zero)
        }
        ElseIf (Local1 == 3)
        {
            Local2 &= 0xFFFFFFFF
            Local3 = Zero - 9
            If (Local2 < FDLM)
            {
                If (SSTD (Arg0, Local2))
                {
                    XSTQ (TGRL (Arg0) + TSCL, XVWD (TGRL (Arg0) + TSCL, Ones) | (One << Local2))
                    Local3 = Zero
                }
                Else
                {
                    // Closing any descriptor drops the process's locks on that file.
                    Local4 = UFDL (Arg0, Local2)
                    If (Local4) { RLRL (RLKY (Local4), XVWD (Arg0 + TSPR, Ones)) }
                    Local3 = FDCL (FDSA (Arg0, Local2))
                }
            }
        }
        ElseIf (Local1 == 4 || Local1 == 6) // stat or lstat
        {
            Local4 = Zero
            If (Local1 == 6) { Local4 = 0x100 }
            Local3 = SYFS (Arg0, 0xFFFFFF9C, Local2, XVWD (Local0 + 9 * 8, Ones), Local4)
        }
        ElseIf (Local1 == 5) // fstat
        {
            Local3 = SYFS (Arg0, Local2 & 0xFFFFFFFF, Zero, XVWD (Local0 + 9 * 8, Ones), 0x1000)
        }
        ElseIf (Local1 == 7) // poll
        {
            Local4 = XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF
            Local5 = Ones
            If (!(Local4 >> 31))
            {
                Local5 = MNOW () + Local4 * 1000000
            }
            Local3 = SYPL (Arg0, Local0, Local5)
            If (Local3 == Ones) { Return (Zero) }
        }
        ElseIf (Local1 == 8)
        {
            Local3 = SYLS (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 9)
        {
            Local3 = SYMM (Arg0, Local0)
            If (Local3 == Zero - 22 && SYMV)
            {
                // Diagnostics: the gap logger keys on the length only.
                Decrement (SYMV)
                PNUM ("mmap EINVAL addr=0x", XVWD (Local0 + 8 * 8, Ones))
                PNUM (" len=0x", XVWD (Local0 + 9 * 8, Ones))
                PNUM (" prot=0x", XVWD (Local0 + 12 * 8, Ones))
                PNUM (" flags=0x", XVWD (Local0 + 5 * 8, Ones))
                PNUM (" fd=0x", XVWD (Local0 + 7 * 8, Ones))
                PNUM (" off=0x", XVWD (Local0 + 6 * 8, Ones))
                PUTS ("")
            }
        }
        ElseIf (Local1 == 10) // mprotect
        {
            Local3 = UPRT (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 11)
        {
            Local3 = SYMU (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones))
        }
        ElseIf (Local1 == 28) // madvise
        {
            Local3 = SYMA (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 25) // mremap
        {
            Local3 = SYMR (Arg0, Local0)
        }
        ElseIf (Local1 == 13 || Local1 == 14)
        {
            Local4 = XVWD (Local0 + 9 * 8, Ones)
            Local5 = XVWD (Local0 + 12 * 8, Ones)
            Local6 = XVWD (Local0 + 5 * 8, Ones)
            If (Local1 == 13) { Local3 = SGAC (Arg0, Local2 & 0xFFFFFFFF, Local4, Local5, Local6) }
            Else { Local3 = SGMS (Arg0, Local2 & 0xFFFFFFFF, Local4, Local5, Local6) }
        }
        ElseIf (Local1 == 15) { Return (SGRT (Arg0, Local0)) }
        ElseIf (Local1 == 131) { Local3 = SYAS (Arg0, Local0) }
        ElseIf (Local1 == 62)
        {
            Local3 = SGKL (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 16)
        {
            Local3 = SYIO (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones))
        }
        ElseIf (Local1 == 17) // pread64
        {
            Local4 = XVWD (Local0 + 5 * 8, Ones)
            If (Local4 >> 63) { Local3 = Zero - 22 }
            ElseIf (SSTD (Arg0, Local2 & 0xFFFFFFFF)) { Local3 = Zero - 29 }
            Else
            {
                Local3 = SYFR (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                    XVWD (Local0 + 12 * 8, Ones), Local4)
            }
        }
        ElseIf (Local1 == 18) // pwrite64
        {
            // Write at the given offset, then restore the description's offset.
            Local4 = XVWD (Local0 + 5 * 8, Ones)
            Local5 = UFDL (Arg0, Local2 & 0xFFFFFFFF)
            If (Local4 >> 63) { Local3 = Zero - 22 }
            ElseIf (SSTD (Arg0, Local2 & 0xFFFFFFFF)) { Local3 = Zero - 29 }
            ElseIf (!Local5) { Local3 = Zero - 9 }
            Else
            {
                Local6 = XVWD (Local5, Ones)
                If (SKLK (Local6) || Local6 == KSND || Local6 == MSND)
                {
                    Local3 = Zero - 29 // ESPIPE
                }
                Else
                {
                    Local6 = XVWD (Local5 + 8, Ones)
                    XSTQ (Local5 + 8, Local4)
                    Local3 = SYWR (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                        XVWD (Local0 + 12 * 8, Ones))
                    XSTQ (Local5 + 8, Local6)
                }
            }
        }
        ElseIf (Local1 == 19) // readv on open descriptions
        {
            If (INFD (Arg0, Local2)) { Local3 = INIO (Arg0, Local0) }
            Else
            {
                Local3 = SKRV (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                    XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF, 0x100)
            }
            If (Local3 == Ones)
            {
                SKBK (Arg0)
                Return (Zero)
            }
        }
        ElseIf (Local1 == 20) // writev
        {
            If (INFD (Arg0, Local2)) { Local3 = INIO (Arg0, Local0) }
            Else
            {
                Local3 = SYWV (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                    XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
            }
            If (Local3 == Ones)
            {
                SKBK (Arg0)
                Return (Zero)
            }
        }
        ElseIf (Local1 == 21) // access
        {
            Local3 = SYAC (Arg0, 0xFFFFFF9C, Local2, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 89) // readlink
        {
            Local3 = PCRL (Arg0, 0xFFFFFF9C, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones))
        }
        ElseIf (Local1 == 267) // readlinkat
        {
            Local3 = PCRL (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones), XVWD (Local0 + 5 * 8, Ones))
        }
        ElseIf (Local1 == 88) // symlink
        {
            Local3 = VSLK (Arg0, 0xFFFFFF9C, Local2, XVWD (Local0 + 9 * 8, Ones))
        }
        ElseIf (Local1 == 266) // symlinkat
        {
            Local3 = VSLK (Arg0, XVWD (Local0 + 9 * 8, Ones), Local2,
                XVWD (Local0 + 12 * 8, Ones))
        }
        ElseIf (Local1 == 86) // link
        {
            Local3 = VLNK (Arg0, 0xFFFFFF9C, Local2, 0xFFFFFF9C, XVWD (Local0 + 9 * 8, Ones), Zero)
        }
        ElseIf (Local1 == 265) // linkat
        {
            Local3 = VLNK (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones), XVWD (Local0 + 5 * 8, Ones),
                XVWD (Local0 + 7 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 221) // fadvise64: advice only, nothing to do
        {
            Local3 = Zero
        }
        ElseIf (Local1 == 35) // nanosleep
        {
            Local3 = SYNS (Arg0, Local2)
            If (Local3 == Ones)
            {
                XSTQ (Local0 + 14 * 8, Zero)
                Return (Zero)
            }
        }
        ElseIf (Local1 == 36) // getitimer
        {
            Local3 = SYIT (Arg0, Local2 & 0xFFFFFFFF, Zero, XVWD (Local0 + 9 * 8, Ones), Zero)
        }
        ElseIf (Local1 == 38) // setitimer
        {
            Local3 = SYIT (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones), One)
        }
        ElseIf (Local1 == 228) // clock_gettime
        {
            Local3 = CKGT (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones))
        }
        ElseIf (Local1 == 229) // clock_getres
        {
            Local3 = CKRS (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones))
        }
        ElseIf (Local1 == 230) // clock_nanosleep
        {
            Local3 = SYCN (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones), XVWD (Local0 + 12 * 8, Ones))
            If (Local3 == Ones)
            {
                XSTQ (Local0 + 14 * 8, Zero)
                Return (Zero)
            }
        }
        ElseIf (Local1 == 24) // sched_yield: requeue behind other runnable tasks
        {
            XSTQ (Local0 + 14 * 8, Zero)
            SQAP (Arg0)
            Return (Zero)
        }
        ElseIf (Local1 == 309) // getcpu: CPU index and NUMA node 0
        {
            Local3 = Zero
            XSTQ (XADR (GCBF), XIDX ())
            If (Local2 && !UCOP (Arg0, Local2, XADR (GCBF), 4)) { Local3 = Zero - 14 }
            Local4 = XVWD (Local0 + 9 * 8, Ones)
            XSTQ (XADR (GCBF), Zero)
            If (Local4 && !UCOP (Arg0, Local4, XADR (GCBF), 4)) { Local3 = Zero - 14 }
        }
        ElseIf (Local1 == 324) // membarrier
        {
            Local3 = SYMB (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 32) // dup
        {
            Local3 = SYFC (Arg0, Local2 & 0xFFFFFFFF, Zero, Zero)
        }
        ElseIf (Local1 == 33 || Local1 == 292) // dup2, dup3
        {
            Local2 &= 0xFFFFFFFF
            Local4 = XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF
            Local5 = Zero
            If (Local1 == 292) { Local5 = XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF }
            If (Local1 == 292 && (Local2 == Local4 || (Local5 & ~0x80000)))
            {
                Local3 = Zero - 22
            }
            Else
            {
                Local3 = SYDP (Arg0, Local2, Local4)
                If (Local3 < Zero - 4095 && Local5)
                {
                    FDSC (Arg0, Local4, One)
                }
            }
        }
        ElseIf (Local1 == 213 || Local1 == 291) // epoll_create, epoll_create1
        {
            Local3 = Zero - 22
            If (Local1 == 291) { Local3 = EPCR (Arg0, Local2 & 0xFFFFFFFF) }
            ElseIf ((Local2 & 0xFFFFFFFF) && !((Local2 >> 31) & One)) { Local3 = EPCR (Arg0, Zero) }
        }
        ElseIf (Local1 == 284 || Local1 == 290) // eventfd, eventfd2
        {
            Local4 = Zero
            If (Local1 == 290) { Local4 = XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF }
            Local3 = EFCR (Arg0, Local2, Local4)
        }
        ElseIf (Local1 == 233) // epoll_ctl
        {
            Local3 = EPCT (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF,
                XVWD (Local0 + 12 * 8, Ones), XVWD (Local0 + 5 * 8, Ones))
        }
        ElseIf (Local1 == 232 || Local1 == 281) // epoll_wait, epoll_pwait
        {
            Local3 = EPWT (Arg0, Local0)
            If (Local3 == Ones) { Return (Zero) }
        }
        ElseIf (Local1 == 319) // memfd_create
        {
            Local3 = MFON (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 77) // ftruncate
        {
            Local4 = UFDL (Arg0, Local2 & 0xFFFFFFFF)
            Local3 = Zero - 9
            If (Local4)
            {
                If (XVWD (Local4, Ones) == XADR (MFND))
                {
                    Local3 = MFSZ (Local4, XVWD (Local0 + 9 * 8, Ones))
                }
                Else { Local3 = FTRN (Local4, XVWD (Local0 + 9 * 8, Ones)) }
            }
        }
        ElseIf (Local1 == 293) // pipe2
        {
            Local3 = SYPI (Arg0, Local0, Local2, XVWD (Local0 + 9 * 8, Ones))
        }
        ElseIf (Local1 == 53) // socketpair
        {
            Local4 = XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF
            Local3 = Zero - 97 // EAFNOSUPPORT
            If ((Local2 & 0xFFFFFFFF) == One)
            {
                Local3 = Zero - 94 // ESOCKTNOSUPPORT
                Local5 = Local4 & ~0x80800
                If (Local5 == One || Local5 == 2 || Local5 == 5) // STREAM, DGRAM, SEQPACKET
                {
                    Local3 = Zero - 93 // EPROTONOSUPPORT
                    If (!(XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF))
                    {
                        Local3 = SKPA (Arg0, Local4, XVWD (Local0 + 5 * 8, Ones))
                    }
                }
            }
        }
        ElseIf (Local1 == 41) // socket
        {
            Local3 = SKSO (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF,
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 42 || Local1 == 49) // connect or bind
        {
            Local4 = XVWD (Local0 + 9 * 8, Ones)
            Local5 = XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF
            If (INFD (Arg0, Local2))
            {
                If (Local1 == 49) { Local3 = INBD (Arg0, Local2, Local4, Local5) }
                Else
                {
                    Local3 = INCN (Arg0, Local2, Local4, Local5)
                    If (Local3 == Ones)
                    {
                        SKBK (Arg0)
                        Return (Zero)
                    }
                }
            }
            ElseIf (Local1 == 42) { Local3 = SKCO (Arg0, Local2, Local4, Local5) }
            Else { Local3 = SKBD (Arg0, Local2, Local4, Local5) }
        }
        ElseIf (Local1 == 51 || Local1 == 52) // getsockname, getpeername
        {
            Local3 = INGN (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones), Local1 == 52)
        }
        ElseIf (Local1 == 43 || Local1 == 288) // accept or accept4
        {
            Local3 = SKIO (Arg0, Local0)
            If (Local3 == Ones)
            {
                SKBK (Arg0)
                Return (Zero)
            }
        }
        ElseIf (Local1 >= 44 && Local1 <= 47) // sendto, recvfrom, sendmsg, recvmsg
        {
            Local3 = SKIO (Arg0, Local0)
            If (Local3 == Ones)
            {
                SKBK (Arg0)
                Return (Zero)
            }
        }
        ElseIf (Local1 == 48 || Local1 == 54 || Local1 == 55) // shutdown, setsockopt, getsockopt
        {
            Local3 = INSY (Arg0, Local0)
        }
        ElseIf (Local1 == 50) // listen
        {
            Local4 = INFD (Arg0, Local2)
            If (Local4) { Local3 = TPLS (Local4, XVWD (Local0 + 9 * 8, Ones)) }
            Else { Local3 = SKLS (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones)) }
        }
        ElseIf (Local1 == 57 || Local1 == 56 || Local1 == 58) // fork, clone, vfork
        {
            // clone accepts threads, plain fork (SIGCHLD) and musl posix_spawn's
            // CLONE_VM | CLONE_VFORK | SIGCHLD, each with an optional new stack.
            Local3 = Zero - 22
            Local5 = Local1 == 58
            Local6 = Zero
            If (Local1 == 56)
            {
                Local6 = XVWD (Local0 + 9 * 8, Ones)
                If (Local2 == 0x4111) { Local5 = One }
            }
            // Only a lone leader can lend its address space to a vfork child.
            If (TGOT (Arg0) || TGRL (Arg0) != Arg0) { Local5 = Zero }
            If (Local1 == 56 && (Local2 & 0x10900) == 0x10900) // CLONE_VM | CLONE_SIGHAND | CLONE_THREAD
            {
                Local4 = MNOW ()
                Local3 = SYTC (Arg0, Local0, Local2)
                PLAT (Arg0, Local1, Local4)
            }
            ElseIf (Local1 != 56 || Local2 == 17 || Local2 == 0x4111)
            {
                Local4 = MNOW ()
                Local3 = SYFK (Arg0, Local0, Local5, Local6)
                PLAT (Arg0, Local1, Local4)
                If (Local5 && Local3 < Zero - 4095) { Return (Zero) }
            }
        }
        ElseIf (Local1 == 59) // execve
        {
            If (TGOT (Arg0))
            {
                // The other threads exit first, then the syscall restarts.
                TGKL (Arg0)
                XSTQ (Local0 + 15 * 8, XVWD (Local0 + 15 * 8, Ones) - 2)
                SQAP (Arg0)
                Return (Zero)
            }
            If (TGRL (Arg0) != Arg0) { TADP (Arg0) }
            Local4 = MNOW ()
            Local3 = SYEX (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones))
            PLAT (Arg0, Local1, Local4)
            If (!Local3) { Return (One) }
        }
        ElseIf (Local1 == 61 || Local1 == 247) // wait4, waitid (SYWT reads RAX)
        {
            Local3 = SYWT (Arg0, Local0)
            If (Local3 == Ones)
            {
                XSTQ (XVWD (Arg0 + TSPR, Ones) + PRWT, Arg0)
                Return (Zero)
            }
        }
        ElseIf (Local1 == 63) // uname
        {
            Local3 = Zero - 14 // EFAULT
            If (UCOP (Arg0, Local2, XADR (UTSN), SizeOf (UTSN))) { Local3 = Zero }
        }
        ElseIf (Local1 == 73) // flock: advisory, granted at once (one user, no contention tracking)
        {
            Local4 = XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF
            Local5 = Local4 & ~4 // LOCK_NB
            If (!UFDL (Arg0, Local2 & 0xFFFFFFFF) && !SSTD (Arg0, Local2 & 0xFFFFFFFF))
            {
                Local3 = Zero - 9
            }
            ElseIf (Local5 != One && Local5 != 2 && Local5 != 8) { Local3 = Zero - 22 }
            Else { Local3 = Zero }
        }
        ElseIf (Local1 == 72) // fcntl
        {
            Local3 = SYFC (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF,
                XVWD (Local0 + 12 * 8, Ones))
        }
        ElseIf (Local1 == 74 || Local1 == 75) // fsync, fdatasync
        {
            Local4 = UFDL (Arg0, Local2 & 0xFFFFFFFF)
            Local3 = Zero - 9
            If (Local4)
            {
                Local3 = Zero - 22
                Local5 = XVWD (Local4, Ones)
                If (!SKLK (Local5) && XVWD (Local5 + VNFS, Ones))
                {
                    Local3 = EXWB (Local5)
                    If (!Local3)
                    {
                        EXVL = XVWD (Local5 + VNFS, Ones)
                        Local3 = Zero - 5
                        If (EXSY ())
                        {
                            // Return once the barrier is on the disk.
                            Local6 = XBFS ()
                            Local7 = XBFC (Local6)
                            If (!Local7)
                            {
                                DKPK (Arg0, Local0, Local1, Local6)
                                Return (Zero)
                            }
                            If (Local7 == One) { Local3 = Zero }
                        }
                    }
                }
            }
        }
        ElseIf (Local1 == 162 || Local1 == 306) // sync, syncfs
        {
            EXWA ()
            Local3 = Zero
            Local6 = XBFS ()
            If (Local6 && !XBFC (Local6))
            {
                DKPK (Arg0, Local0, Local1, Local6)
                Return (Zero)
            }
        }
        ElseIf (Local1 == 79) // getcwd
        {
            Local3 = VGCD (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones))
        }
        ElseIf (Local1 == 80) // chdir
        {
            Local3 = VCHD (Arg0, Local2)
        }
        ElseIf (Local1 == 81) // fchdir
        {
            Local3 = VFCD (Arg0, Local2)
        }
        ElseIf (Local1 == 137 || Local1 == 138) // statfs, fstatfs
        {
            Local3 = SYFT (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones), Local1 == 138)
        }
        ElseIf (Local1 == 83 || Local1 == 258) // mkdir, mkdirat
        {
            Local4 = 0xFFFFFF9C
            Local5 = XVWD (Local0 + 9 * 8, Ones)
            If (Local1 == 258)
            {
                Local4 = Local2
                Local2 = Local5
                Local5 = XVWD (Local0 + 12 * 8, Ones)
            }
            Local3 = VCRE (Arg0, Local4, Local2, 0x4000 | (Local5 & 0x1FF & ~VMSK (Arg0)))
            If (Local3 < Zero - 4095) { Local3 = Zero }
        }
        ElseIf (Local1 == 82) // rename
        {
            Local3 = VREN (Arg0, 0xFFFFFF9C, Local2, 0xFFFFFF9C, XVWD (Local0 + 9 * 8, Ones))
        }
        ElseIf (Local1 == 264) // renameat
        {
            Local3 = VREN (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones), XVWD (Local0 + 5 * 8, Ones))
        }
        ElseIf (Local1 == 84 || Local1 == 87) // rmdir, unlink
        {
            Local4 = Zero
            If (Local1 == 84) { Local4 = 0x200 }
            Local3 = VUNL (Arg0, 0xFFFFFF9C, Local2, Local4)
        }
        ElseIf (Local1 == 263) // unlinkat
        {
            Local3 = VUNL (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 90 || Local1 == 268) // chmod, fchmodat
        {
            Local4 = 0xFFFFFF9C // AT_FDCWD
            Local5 = XVWD (Local0 + 9 * 8, Ones)
            If (Local1 == 268)
            {
                Local4 = Local2
                Local2 = Local5
                Local5 = XVWD (Local0 + 12 * 8, Ones)
            }
            Local3 = UENT (Arg0, Local2, Local4)
            If (Local3 < Zero - 4095) { Local3 = VCHM (Local3, Local5) }
        }
        ElseIf (Local1 == 91) // fchmod
        {
            Local4 = UFDL (Arg0, Local2 & 0xFFFFFFFF)
            Local3 = Zero - 9 // EBADF
            If (Local4)
            {
                Local5 = XVWD (Local4, Ones)
                Local3 = Zero - 95 // EOPNOTSUPP
                If (!SKLK (Local5) && Local5 != XADR (MFND))
                {
                    Local3 = VCHM (Local5, XVWD (Local0 + 9 * 8, Ones))
                }
            }
            ElseIf (SSTD (Arg0, Local2 & 0xFFFFFFFF)) { Local3 = Zero - 30 }
        }
        ElseIf (Local1 == 95) // umask
        {
            Local3 = VMSK (Arg0)
            XSTQ (TGRL (Arg0) + TSUM, 0x200 | (Local2 & 0x1FF))
        }
        ElseIf (Local1 == 158)
        {
            Local4 = XVWD (Local0 + 9 * 8, Ones)
            Local3 = Zero - 22
            If (Local2 == 0x1002 && Local4 < USTP) // ARCH_SET_FS
            {
                XSTQ (Arg0 + TSFS, Local4)
                Local3 = Zero
            }
            ElseIf (Local2 == 0x1001 && Local4 < USTP) // ARCH_SET_GS
            {
                XSTQ (Arg0 + TSGS, Local4)
                Local3 = Zero
            }
            ElseIf (Local2 == 0x1003 || Local2 == 0x1004) // ARCH_GET_FS, ARCH_GET_GS
            {
                Local5 = TSFS
                If (Local2 == 0x1004) { Local5 = TSGS }
                XSTQ (XADR (SKCN), XVWD (Arg0 + Local5, Ones))
                Local3 = Zero - 14
                If (UCOP (Arg0, Local4, XADR (SKCN), 8)) { Local3 = Zero }
            }
        }
        ElseIf (Local1 == 39 || Local1 == 186 || Local1 == 218) // getpid / gettid / set_tid_address
        {
            // libc uses set_tid_address to initialize its thread ID.
            If (Local1 == 218) { XSTQ (Arg0 + TSCT, Local2) }
            Local3 = XVWD (XVWD (Arg0 + TSPR, Ones) + PRID, Ones)
            If (Local1 != 39 && XVWD (Arg0 + TSTD, Ones)) { Local3 = XVWD (Arg0 + TSTD, Ones) }
        }
        ElseIf (Local1 == 202) // futex
        {
            Local3 = SYFX (Arg0, Local0)
            If (Local3 == Ones) { Return (Zero) }
        }
        ElseIf (Local1 == 200) // tkill
        {
            Local3 = SGTK (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF, Ones)
        }
        ElseIf (Local1 == 234) // tgkill
        {
            Local3 = SGTK (Arg0, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF,
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF, Local2 & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 129) // rt_sigqueueinfo
        {
            Local3 = SGTQ (Arg0, Local2 & 0xFFFFFFFF, Ones,
                XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF, XVWD (Local0 + 12 * 8, Ones))
        }
        ElseIf (Local1 == 297) // rt_tgsigqueueinfo
        {
            Local3 = SGTQ (Arg0, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF, Local2 & 0xFFFFFFFF,
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF, XVWD (Local0 + 5 * 8, Ones))
        }
        ElseIf (Local1 == 157) // prctl
        {
            Local3 = SYPC (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones))
        }
        ElseIf (Local1 == 102 || Local1 == 104 || Local1 == 107 || Local1 == 108)
        {
            Local3 = UEID (Arg0) // uid, gid, effective uid and effective gid
        }
        ElseIf (Local1 == 99) // sysinfo
        {
            Local3 = SYSN (Arg0, Local2)
        }
        ElseIf (Local1 == 204) // sched_getaffinity
        {
            Local3 = SYAF (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones))
        }
        ElseIf (Local1 == 109) // setpgid
        {
            Local3 = JCSG (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 112) // setsid
        {
            Local3 = JCSS (Arg0)
        }
        ElseIf (Local1 == 111 || Local1 == 121 || Local1 == 124) // getpgrp, getpgid, getsid
        {
            Local4 = Zero
            If (Local1 != 111) { Local4 = Local2 & 0xFFFFFFFF }
            Local3 = JCGG (Arg0, Local4, Local1 == 124)
        }
        ElseIf (Local1 == 110) // getppid
        {
            Local4 = XVWD (XVWD (Arg0 + TSPR, Ones) + PRPA, Ones)
            Local3 = Zero
            If (Local4) { Local3 = XVWD (Local4 + PRID, Ones) }
        }
        ElseIf (Local1 == 97) // getrlimit
        {
            Local4 = XVWD (Local0 + 9 * 8, Ones)
            Local3 = Zero - 14
            If (Local4) { Local3 = SYRL (Arg0, Local2 & 0xFFFFFFFF, Local4) }
        }
        ElseIf (Local1 == 302) // prlimit64
        {
            Local4 = XVWD (Arg0 + TSPR, Ones)
            Local2 &= 0xFFFFFFFF
            Local3 = Zero - 3 // ESRCH
            If (!Local2 || Local2 == XVWD (Local4 + PRID, Ones))
            {
                Local3 = Zero - One // EPERM for limit changes
                If (!XVWD (Local0 + 12 * 8, Ones))
                {
                    Local3 = SYRL (Arg0, XVWD (Local0 + 9 * 8, Ones) & 0xFFFFFFFF,
                        XVWD (Local0 + 5 * 8, Ones))
                }
            }
        }
        ElseIf (Local1 == 217) // getdents64
        {
            Local3 = SYGD (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 257)
        {
            Local3 = SYOP (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones), XVWD (Local0 + 5 * 8, Ones))
        }
        ElseIf (Local1 == 262)
        {
            Local3 = SYFS (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones), XVWD (Local0 + 5 * 8, Ones))
        }
        ElseIf (Local1 == 332) // statx
        {
            Local3 = SYSX (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF, XVWD (Local0 + 5 * 8, Ones) & 0xFFFFFFFF,
                XVWD (Local0 + 7 * 8, Ones))
        }
        ElseIf (Local1 == 98) // getrusage: no resource accounting, all zero
        {
            Local3 = Zero - 22
            Local4 = Local2 & 0xFFFFFFFF
            If (Local4 == Zero || Local4 == One || Local4 == 0xFFFFFFFF)
            {
                Local3 = Zero
                If (!UCOP (Arg0, XVWD (Local0 + 9 * 8, Ones), XADR (WRUS), SizeOf (WRUS)))
                {
                    Local3 = Zero - 14
                }
            }
        }
        ElseIf (Local1 == 280) // utimensat: timestamps are not stored, check the target
        {
            Local3 = SYUT (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 5 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 261) // futimesat
        {
            Local3 = SYUT (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones), Zero)
            If (!XVWD (Local0 + 9 * 8, Ones)) { Local3 = Zero - 14 }
        }
        ElseIf (Local1 == 235 || Local1 == 132) // utimes, utime
        {
            Local3 = SYUT (Arg0, 0xFFFFFF9C, Local2, Zero)
            If (!Local2) { Local3 = Zero - 14 }
        }
        // chown, lchown, fchown, fchownat: ownership is not stored and every
        // file belongs to root (stat reports UID and GID 0), so like
        // utimensat they succeed once the target exists. apk sets the owner
        // of every file it installs.
        ElseIf (Local1 == 92 || Local1 == 94) // chown, lchown
        {
            Local4 = Zero
            If (Local1 == 94) { Local4 = 0x100 } // AT_SYMLINK_NOFOLLOW
            Local3 = SYUT (Arg0, 0xFFFFFF9C, Local2, Local4)
            If (!Local2) { Local3 = Zero - 14 }
        }
        ElseIf (Local1 == 93) // fchown
        {
            Local3 = SYUT (Arg0, Local2 & 0xFFFFFFFF, Zero, Zero)
        }
        ElseIf (Local1 == 260) // fchownat
        {
            Local3 = SYUT (Arg0, Local2 & 0xFFFFFFFF, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 7 * 8, Ones) & 0xFFFFFFFF)
            If (!XVWD (Local0 + 9 * 8, Ones)) { Local3 = Zero - 14 }
        }
        ElseIf (Local1 == 269) // faccessat
        {
            Local3 = SYAC (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 318) // getrandom
        {
            Local3 = SYGR (Arg0, Local2, XVWD (Local0 + 9 * 8, Ones),
                XVWD (Local0 + 12 * 8, Ones) & 0xFFFFFFFF)
        }
        ElseIf (Local1 == 271) // ppoll
        {
            Local3 = SYPP (Arg0, Local0)
            If (Local3 == Ones) { Return (Zero) }
        }
        If (NSYL && (Local3 >> 63)) { NSYC (Arg0, Local0, Local1, Local3) }
        XSTQ (Local0 + 14 * 8, Local3)
        Return (One)
    }

    Method (SQAP, 1, NotSerialized)
    {
        XVWD (Arg0, Zero)
        If (SQTL) { XVWD (SQTL, Arg0) }
        Else { SQHD = Arg0 }
        SQTL = Arg0
        If (SIDL)
        {
            Local0 = FindSetRightBit (SIDL) - One
            SIDL &= ~(One << Local0)
            Local1 = XVWD (XADR (SIDS) + Local0 * 8, Ones)
            If (X2EN)
            {
                LREG (0x300, (Local1 << 32) | RSVC)
            }
            Else
            {
                // Wait for the previous xAPIC ICR write to finish.
                While (LREG (0x300, Ones) & 0x1000) {}
                LREG (0x310, Local1 << 24)
                LREG (0x300, RSVC)
            }
        }
    }

    Method (STAL, 0, NotSerialized)
    {
        Local0 = WRIT
        If (XNXE ()) { Local0 |= NOEX }
        Return (VALL (TSIZ, Local0))
    }

    // Build a 15-register interrupt frame plus the five hardware slots.
    Method (SFRM, 4, NotSerialized)
    {
        Local0 = Arg0 + TSIZ
        Local1 = Arg3
        Local2 = UCSL
        Local3 = UDSL
        If (!Arg3)
        {
            Local0 -= 8
            Local1 = Local0
            Local2 = CSLE
            Local3 = DSLE
            XVWD (Local0, TEXA)
        }
        Local0 -= 20 * 8
        XSTQ (Local0 + 8 * 8, Arg2)    // RDI
        XVWD (Local0 + 15 * 8, Arg1)   // RIP
        XVWD (Local0 + 16 * 8, Local2) // CS
        XVWD (Local0 + 17 * 8, 0x202)  // RFLAGS with IF set
        XVWD (Local0 + 18 * 8, Local1) // RSP
        XVWD (Local0 + 19 * 8, Local3) // SS
        XVWD (Arg0 + TSFR, Local0)
        XSTQ (Arg0 + TSAR, Arg2)
    }

    Method (SSPN, 2, NotSerialized)
    {
        If (!Arg0) { Return (Zero) }
        Local0 = STAL ()
        If (!Local0) { Return (Zero) }
        SFRM (Local0, Arg0, Arg1, Zero)
        SQAP (Local0)
        Return (Local0)
    }

    // Copy a bounded boot argument to the freshly zeroed user stack page.
    Method (UARG, 3, NotSerialized)
    {
        Local0 = Zero
        While (Local0 < Arg2)
        {
            Local1 = XBYT (Arg0 + Local0)
            If (!Local1) { Return (Local0) }
            XSTB (Arg1 + Local0, Local1)
            Increment (Local0)
        }
        If (XBYT (Arg0 + Local0)) { Return (Ones) }
        Return (Local0)
    }

    Name (EPTH, Buffer () { "PATH=/bin" })

    // Build argc/argv, PATH=/bin, and a minimal auxiliary vector.
    // The first '|' in the module string separates two optional arguments.
    Method (USTK, 2, NotSerialized)
    {
        // argc, argv, envp and auxv, then AT_RANDOM at 352, PATH at 368,
        // the name at 384 and the arguments at 448, all in the top page.
        Local0 = USTP - 2048
        Local1 = UPHY (Arg0, Local0, WRIT)
        If (!Local1) { Return (Zero) }
        Local2 = One
        XSTQ (Local1 + 8, Local0 + 384)
        If (UARG (UPNM, Local1 + 384, 63) == Ones) { Return (Zero) }
        If (Arg1)
        {
            Local3 = UARG (Arg1, Local1 + 448, 807)
            If (Local3 == Ones) { Return (Zero) }
            If (Local3)
            {
                Local2 = 2
                XSTQ (Local1 + 16, Local0 + 448)
                Local4 = Zero
                While (Local4 < Local3)
                {
                    If (XBYT (Local1 + 448 + Local4) == 0x7C)
                    {
                        XSTB (Local1 + 448 + Local4, Zero)
                        XSTQ (Local1 + 24, Local0 + 449 + Local4)
                        Local2 = 3
                        Break
                    }
                    Increment (Local4)
                }
            }
        }
        XSTQ (Local1, Local2)
        XMOV (Local1 + 368, XADR (EPTH), SizeOf (EPTH))
        XSTQ (Local1 + (Local2 + 2) * 8, Local0 + 368)
        UXRN (Local1 + 352)
        UXAV (Arg0, Local1 + (Local2 + 4) * 8, Local0 + 352)
        Return (Local0)
    }

    Method (USPN, 2, NotSerialized)
    {
        Local0 = STAL ()
        If (!Local0) { Return (Zero) }
        Local2 = PALC ()
        If (!Local2)
        {
            VUNM (Local0, TSIZ)
            Return (Zero)
        }
        XCLR (HHDO + Local2)
        XVWD (Local0 + TSCR, Local2)
        Local1 = ELLD (Local0, Arg1)
        If (!Local1)
        {
            SDEL (Local0)
            Return (Zero)
        }
        XSTQ (Local0 + TSFX, 0x037F) // x87 control word
        XSTQ (Local0 + TSFX + 24, 0x1F80) // MXCSR
        Local3 = USTK (Local0, Arg0)
        If (!Local3)
        {
            SDEL (Local0)
            Return (Zero)
        }
        If (!FDTA (Local0))
        {
            SDEL (Local0)
            Return (Zero)
        }
        If (!PRAL (Local0, UPID, Zero))
        {
            SDEL (Local0)
            Return (Zero)
        }
        Local2 = UPNM
        Local4 = Zero
        If (Local2)
        {
            While (Local4 < 15 && XBYT (Local2 + Local4)) { Increment (Local4) }
        }
        PCEX (XVWD (Local0 + TSPR, Ones), Local0, Local2, Local4, Local3)
        SFRM (Local0, Local1, Zero, Local3)
        XSTQ (Local0 + TSSS, Local3)
        SQAP (Local0)
        Return (Local0)
    }

    Method (SSTP, 0, NotSerialized)
    {
        WKFL ()
        DKNT ()
        SKNT ()
        Local0 = SQHD
        If (!Local0)
        {
            If (EXDH) { EXPW () }
            // Publish idle under the queue lock. IF stays clear until
            // XWAI's sti/hlt, so an early IPI remains pending.
            Local5 = XIDX ()
            Local6 = LREG (0x20, Ones)
            If (!X2EN) { Local6 >>= 24 }
            XVWD (XADR (SIDS) + Local5 * 8, Local6)
            Local5 = One << Local5
            SIDL |= Local5
            XSUL ()
            Local1 = XWAI (Zero)
            XSLK ()
            SIDL &= ~Local5
            TACK (Local1)
            Return (Zero)
        }

        SQHD = XVWD (Local0, Ones)
        If (!SQHD) { SQTL = Zero }
        Local2 = Zero
        Local4 = XVWD (Local0 + TSCR, Ones)
        If (Local4) { Local2 = Local0 + TSIZ }
        While (One)
        {
            Local3 = XVWD (Local0 + TSFR, Ones)
            If (Local4)
            {
                If (XVWD (Local0 + TSKX, Ones))
                {
                    PREX (Local0, Zero, Zero)
                    Return (Zero)
                }
                If (JCPK (Local0)) { Return (Zero) } // Parked until SIGCONT
                Local5 = SGDL (Local0, Local3)
                If (Local5 > 0xFF)
                {
                    JCSP (Local0, Local5 & 0xFF)
                    Return (Zero)
                }
                If (Local5)
                {
                    PREX (Local0, Local5, One)
                    Return (Zero)
                }
            }
            If (Local2 && (XVWD (Local3 + 15 * 8, Ones) >= USTP ||
                XVWD (Local3 + 18 * 8, Ones) >= USTP))
            {
                Local1 = UFEV
                Break
            }
            If (Local4)
            {
                UKRN (Local0, Local4)
                XMSR (0xC0000100, XVWD (Local0 + TSFS, Ones))
                If (XVWD (Local0 + TSGS, Ones)) { XMSR (0xC0000102, XVWD (Local0 + TSGS, Ones)) }
            }
            Increment (SACT)
            XSUL ()
            Local6 = XTSC ()
            Local1 = XRUN (Local3, Local0 + TSFR, Local2, Local4, Local0 + TSFX)
            Local7 = XTSC ()
            If (Local4)
            {
                XMSR (0xC0000100, Zero)
                XMSR (0xC0000102, Zero) // Unconditional: the run may have cleared TSGS.
            }
            // Demand faults on lazy anonymous ranges are resolved without
            // the scheduler lock (UFFT) and the task runs again at once.
            // Only integers are live here. Anything else, a killed task, a
            // deliverable signal or a pending collection (XUEN fails) takes
            // the locked path below.
            // Kernel mappings need no UKRN: the frame and the entry path's
            // stack were mapped when this run started.
            // Per-task syscalls (SYUL) are completed the same way.
            While (Zero && Local4 && (Local1 == PFEV || Local1 == SYEV))
            {
                If (Local1 == PFEV) { XZFL () }
                If (XVWD (Local0 + TSKX, Ones)) { Break }
                If (SGPN (Local0)) { Break } // deliver it on the locked path
                If (!XUEN ()) { Break } // separate test: || evaluates both sides
                If (Local1 == PFEV)
                {
                    XSBL (MMLK)
                    Local5 = UFFT (Local0, XVWD (XVWD (Local0 + TSFR, Ones) - 8, Ones))
                    XSBU (MMLK)
                }
                Else
                {
                    Local5 = SYUL (Local0)
                }
                XULV ()
                If (!Local5) { Break }
                XFFC (Local1 == SYEV)
                Local3 = XVWD (Local0 + TSFR, Ones)
                XMSR (0xC0000100, XVWD (Local0 + TSFS, Ones))
                If (XVWD (Local0 + TSGS, Ones)) { XMSR (0xC0000102, XVWD (Local0 + TSGS, Ones)) }
                Local1 = XRUN (Local3, Local0 + TSFR, Local2, Local4, Local0 + TSFX)
                Local7 = XTSC ()
                XMSR (0xC0000100, Zero)
                XMSR (0xC0000102, Zero)
            }
            // Zero pages for this fault's demand paging and fault-around
            // before retaking the lock (native, integers only).
            If (Local1 == PFEV) { XZFL () }
            XSLK ()
            // Wakeups requested without the lock (XWKA, XWKB, XWKQ).
            If (XWKP ())
            {
                WKFL ()
                SKNT ()
            }
            If (KPRF && Local4)
            {
                Increment (KPLN)
                KPLW += XTSC () - Local7
                KPTH (Local0, 24, XTSC () - Local7)
                KPTH (Local0, 8, Local7 - Local6)
            }
            If (Local4) { PCAC (Local0, Local7 - Local6, Zero) }
            Decrement (SACT)
            If (Local1 == UFEV && !Local4)
            {
                PNUM ("Userspace exception vector=0x", XFLT ())
                PNUM (" RIP=0x", XFRP ())
                PUTS ("")
            }
            If (Local1 == PIVC || Local1 == KBVC || Local1 == MSVC || Local1 == RSVC ||
                Local1 == NIVC || Local1 == DBVC)
            {
                TACK (Local1)
                Continue
            }
            If (Local1 == PFEV)
            {
                // CR2 is stored just below the saved frame for this event.
                Local6 = XTSC ()
                UFCX = One
                Local5 = UFLT (Local0, XVWD (XVWD (Local0 + TSFR, Ones) - 8, Ones))
                UFCX = Zero
                If (KPRF)
                {
                    Increment (KPFN)
                    KPFC += XTSC () - Local6
                    KPTH (Local0, 16, XTSC () - Local6)
                    KPDM ()
                }
                If (Local5) { Continue }
                If (UFPK)
                {
                    // A lazy file page is being read: wait on the disk, then
                    // the faulting instruction runs again.
                    UFPK = Zero
                    DKBK (Local0)
                    Return (Zero)
                }
            }
            If (Local4 && (Local1 == UFEV || Local1 == PFEV))
            {
                SGFT (Local0, XVWD (Local0 + TSFR, Ones))
                Continue
            }
            If (Local1 == SYEV)
            {
                // A killed thread may enter a syscall before it is preempted.
                If (XVWD (Local0 + TSKX, Ones))
                {
                    PREX (Local0, Zero, Zero)
                    Return (Zero)
                }
                Local7 = XVWD (XVWD (Local0 + TSFR, Ones) + 14 * 8, Ones) // RAX, before the frame can go away
                Local6 = XTSC ()
                Local5 = SYSC (Local0)
                If (KPRF)
                {
                    If (Local7 == 9 && Local5 != 2) { KPMM (Local0, XTSC () - Local6) } // TEMP
                    KPSY (Local7, XTSC () - Local6)
                    If (Local5 != 2) { KPTH (Local0, 16, XTSC () - Local6) }
                    KPDM ()
                }
                Local7 = Local0
                If (Local5 == 2) { Local7 = Zero } // The task exited.
                PCAC (Local7, XTSC () - Local6, One)
                SKNT ()
                If (Local5 == 2) { Return (Zero) }
                If (Local5)
                {
                    Local4 = XVWD (Local0 + TSCR, Ones)
                    Continue
                }
                If (SGPN (Local0)) { SGWK (Local0) }
                Return (Zero)
            }
            Break
        }

        If (Local1 == LAVC)
        {
            TACK (Local1)
            SQAP (Local0)
        }
        Else
        {
            If (Local4)
            {
                PREX (Local0, 11, One) // Userspace fault reported as SIGSEGV
                PUTS ("Userspace fault terminated task")
            }
            Else { SDEL (Local0) }
        }
        Return (Local1)
    }

    Method (STST, 0, NotSerialized)
    {
        Local0 = VALL (PGSZ, WRIT)
        If (!Local0) { Return (Zero) }
        Local1 = Local0
        Local2 = Local0 + 32 * 8
        While (Local1 < Local2)
        {
            If (!SSPN (TSTA, Local1)) { Return (Zero) }
            Local1 += 8
        }

        // Every spinning task must be preempted in FIFO order. Retry a
        // round if a pending tick interrupted an entry before it started.
        Local5 = Zero
        While (Local5 < 32)
        {
            Local1 = Local0
            Local5 = Zero
            While (Local1 < Local2)
            {
                If (!SQHD) { Return (Zero) }
                If (XVWD (SQHD + TSAR, Ones) != Local1) { Return (Zero) }
                If (XSTP () != LAVC) { Return (Zero) }
                If (XVWD (Local1, Ones) == One) { Increment (Local5) }
                Local1 += 8
            }
        }
        Local1 = Local0
        While (Local1 < Local2)
        {
            XVWD (Local1, 2)
            Local1 += 8
        }

        // Resumed tasks check their saved register and return through the
        // exit gate. An intervening tick may defer an exit by one round.
        Local3 = HHDO + XCR3 ()
        Local5 = Zero
        While (SQHD)
        {
            Local4 = SQHD
            Local1 = XVWD (Local4 + TSAR, Ones)
            If (!XSTP ())
            {
                If (XVWD (Local1, Ones) != 3 ||
                    (VPRB (Local3, Local4, NOEX) & PRES)) { Return (Zero) }
                Increment (Local5)
            }
        }
        Return (Local5 == 32 && !SQTL && VUNM (Local0, PGSZ))
    }

    // Keep the test state rooted even when a worker outlives the timeout.
    Name (SMTS, Buffer (39) {})
    // Require multiple CPUs to observe another CPU's heartbeat during a
    // local interrupt-disabled sample window.
    Method (SMPT, 0, NotSerialized)
    {
        XSLK ()
        Local0 = XCPU ()
        If (Local0 < 2 || !SMTA) { XSUL () Return (Zero) }
        If (Local0 > 4) { Local0 = 4 }
        Local1 = (XADR (SMTS) + 7) & ~7
        Local2 = Zero
        While (Local2 < Local0)
        {
            If (!SSPN (SMTA, Local1)) { Break }
            Increment (Local2)
        }
        Local4 = MNOW () + 2000000000
        While (XVWD (Local1 + 16, Ones) < Local2)
        {
            If (MNOW () >= Local4) { XSUL () Return (Zero) }
            XSUL ()
            XSTP ()
            XSLK ()
        }
        Local3 = XVWD (Local1 + 8, Ones)
        XSUL ()
        Return (Local2 == Local0 && (Local3 & (Local3 - One)))
    }

    Name (SHBF, Buffer (80) {})
    Name (VROT, Zero)
    Name (VNEW, Zero)
    Name (VLIM, Zero)
    Name (VINO, 2) // Reserve inode 2 for the console
    Name (VNXT, 0)
    Name (VNCH, 8)
    Name (VNPA, 16)
    Name (VNNA, 24)
    Name (VNNL, 32)
    Name (VNDA, 40)
    Name (VNSZ, 48)
    Name (VNTY, 56) // 4 directory, 8 archive file, 0 generated file
    Name (VNID, 64)
    Name (VNFS, 72)
    Name (VNFO, 80)
    Name (VNDB, 384) // Dirty-page bitmap page of a delayed ext4 file, or zero
    Name (VNDQ, 392) // Next node on the EXDH dirty list
    Name (VNSL, 432) // Node size; vfs-cache.asl defines the last fields

    // Pack nodes into allocator pages and reuse detached ext4 nodes.
    Method (VNOD, 4, NotSerialized)
    {
        If (VFRN)
        {
            Local0 = VFRN
            VFRN = XVWD (Local0 + VNXT, Ones)
            Local1 = Zero
            While (Local1 < VNSL)
            {
                XSTQ (Local0 + Local1, Zero)
                Local1 += 8
            }
        }
        Else
        {
            If (VNEW + VNSL > VLIM)
            {
                Local0 = PALC ()
                If (!Local0) { Return (Zero) }
                VNEW = HHDO + Local0
                VLIM = VNEW + PGSZ
                XCLR (VNEW)
            }
            Local0 = VNEW
            VNEW += VNSL
        }
        Increment (VINO)
        XSTQ (Local0 + VNID, VINO)
        XSTQ (Local0 + VNTY, Arg3)
        If (Arg2) { XMOV (Local0 + 88, Arg1, Arg2) }
        XSTQ (Local0 + VNNA, Local0 + 88)
        XSTQ (Local0 + VNNL, Arg2)
        If (!Arg0) { Arg0 = Local0 }
        Else
        {
            Local1 = Arg0 + VNCH
            While (XVWD (Local1, Ones)) { Local1 = XVWD (Local1, Ones) + VNXT }
            XSTQ (Local1, Local0)
        }
        XSTQ (Local0 + VNPA, Arg0)
        Return (Local0)
    }

    Method (VFIN, 3, NotSerialized)
    {
        Local0 = XVWD (Arg0 + VNCH, Ones)
        While (Local0)
        {
            If (XVWD (Local0 + VNNL, Ones) == Arg2)
            {
                Local1 = XVWD (Local0 + VNNA, Ones)
                Local2 = Zero
                While (Local2 < Arg2)
                {
                    If (XBYT (Local1 + Local2) != XBYT (Arg1 + Local2)) { Break }
                    Increment (Local2)
                }
                If (Local2 == Arg2) { Return (Local0) }
            }
            Local0 = XVWD (Local0 + VNXT, Ones)
        }
        Return (Zero)
    }

    // Archive format: eight-byte magic, then aligned records containing
    // u64 name length, u64 data length, name bytes, data bytes and padding.
    Method (RFNX, 1, NotSerialized)
    {
        Return (Arg0 + ((16 + XVWD (Arg0, Ones) + XVWD (Arg0 + 8, Ones) + 7) & ~7))
    }

    // Install a root file or a file within one archive directory.
    Method (RFND, 2, NotSerialized)
    {
        Local0 = VROT
        Local1 = Zero
        While (Local1 < Arg1 && XBYT (Arg0 + Local1) != 0x2F) { Increment (Local1) }
        If (Local1 < Arg1)
        {
            If (!Local1 || Local1 + One == Arg1) { Return (Zero) }
            Local0 = VFIN (VROT, Arg0, Local1)
            If (!Local0) { Local0 = VNOD (VROT, Arg0, Local1, 4) }
            If (!Local0) { Return (Zero) }
            If (XVWD (Local0 + VNTY, Ones) != 4) { Return (Zero) }
            Arg0 += Local1 + One
            Arg1 -= Local1 + One
        }
        If (VFIN (Local0, Arg0, Arg1)) { Return (Zero) }
        Return (VNOD (Local0, Arg0, Arg1, 8))
    }

    Method (RFIN, 2, NotSerialized)
    {
        If (!Arg0 || Arg1 < 8 || (Arg0 & 7) || (Arg1 & 7) ||
            Arg1 > Ones - Arg0)
        {
            Return (Zero)
        }
        If (XVWD (Arg0, Ones) != 0x31305346524C5341) { Return (Zero) }
        Local0 = Arg0 + 8
        Local1 = Arg0 + Arg1
        While (Local0 < Local1)
        {
            Local2 = Local1 - Local0
            If (Local2 < 16) { Return (Zero) }
            Local3 = XVWD (Local0, Ones)
            If (!Local3 || Local3 > 63 || Local3 > Local2 - 16 ||
                XVWD (Local0 + 8, Ones) > Local2 - 16 - Local3)
            {
                Return (Zero)
            }
            Local0 = RFNX (Local0)
        }
        Local0 = Arg0 + 8
        While (Local0 < Local1)
        {
            Local2 = XVWD (Local0, Ones)
            Local3 = RFND (Local0 + 16, Local2)
            If (!Local3) { Return (Zero) }
            XSTQ (Local3 + VNDA, Local0 + 16 + Local2)
            XSTQ (Local3 + VNSZ, XVWD (Local0 + 8, Ones))
            Local0 = RFNX (Local0)
        }
        Return (One)
    }

    Method (RFLI, 0, NotSerialized)
    {
        Local0 = XVWD (VROT + VNCH, Ones)
        While (Local0)
        {
            Local1 = XVWD (Local0 + VNNA, Ones)
            Local2 = Local1 + XVWD (Local0 + VNNL, Ones)
            While (Local1 < Local2)
            {
                PUTC (XBYT (Local1))
                Increment (Local1)
            }
            PUTS ("")
            Local0 = XVWD (Local0 + VNXT, Ones)
        }
    }

    Name (MSHL, Buffer (4096) {})

    Method (RFCT, 2, NotSerialized)
    {
        Local0 = VWAL (VROT, Arg0, Arg1)
        If (Local0 >= Zero - 4095)
        {
            PUTS ("File not found")
            Return (Zero)
        }
        If (XVWD (Local0 + VNTY, Ones) == 4)
        {
            PUTS ("File not found")
            Return (Zero)
        }
        If (VENS (Local0, Zero, XVWD (Local0 + VNSZ, Ones), Zero))
        {
            PUTS ("Read error")
            Return (Zero)
        }
        Local1 = XVWD (Local0 + VNDA, Ones)
        Local2 = XVWD (Local0 + VNSZ, Ones)
        If (!XVWD (Local0 + VNTY, Ones))
        {
            Local1 = XADR (MSHL)
            Local2 = PCGE (Local0, Local1)
        }
        Local2 += Local1
        Local3 = 0x0A
        While (Local1 < Local2)
        {
            Local3 = XBYT (Local1)
            If (Local3 == 0x0A) { PUTC (0x0D) }
            PUTC (Local3)
            Increment (Local1)
        }
        If (Local3 != 0x0A) { PUTS ("") }
        Return (One)
    }

    Method (SHMT, 3, NotSerialized)
    {
        If (Arg1 != SizeOf (Arg2)) { Return (Zero) }
        Local0 = Zero
        While (Local0 < Arg1)
        {
            If (XBYT (Arg0 + Local0) != DerefOf (Index (Arg2, Local0)))
            {
                Return (Zero)
            }
            Increment (Local0)
        }
        Return (One)
    }

    Method (SHCM, 2, NotSerialized)
    {
        Local0 = Arg0
        Local1 = Arg0 + Arg1
        While (Local0 < Local1)
        {
            If (XBYT (Local0) != 0x20) { Break }
            Increment (Local0)
        }
        While (Local1 > Local0)
        {
            If (XBYT (Local1 - One) != 0x20) { Break }
            Decrement (Local1)
        }
        If (Local0 == Local1) { Return (Zero) }

        Local2 = Local0
        While (Local2 < Local1)
        {
            If (XBYT (Local2) == 0x20) { Break }
            Increment (Local2)
        }
        Local3 = Local2 - Local0
        While (Local2 < Local1)
        {
            If (XBYT (Local2) != 0x20) { Break }
            Increment (Local2)
        }
        If (SHMT (Local0, Local3, "help"))
        {
            If (Local2 == Local1) { PUTS ("help, ls, cat <file>") }
            Else { PUTS ("Usage: help") }
        }
        ElseIf (SHMT (Local0, Local3, "ls"))
        {
            If (Local2 == Local1 || SHMT (Local2, Local1 - Local2, "/")) { RFLI () }
            Else { PUTS ("Usage: ls [/]") }
        }
        ElseIf (SHMT (Local0, Local3, "cat"))
        {
            If (Local2 == Local1) { PUTS ("Usage: cat <file>") }
            Else
            {
                If (XBYT (Local2) == 0x2F) { Increment (Local2) }
                RFCT (Local2, Local1 - Local2)
            }
        }
        Else { PUTS ("Unknown command. Type help.") }
        Return (One)
    }

    Method (SHLL, 0, NotSerialized)
    {
        Local0 = XADR (SHBF)
        Local1 = Zero
        Local2 = Zero
        XSLK ()
        PUTS ("ASL shell. Type help.")
        PUTT ("asl> ")
        XSUL ()
        While (One)
        {
            XSLK ()
            If (KBHD == KBTL)
            {
                XSUL ()
                XSTP ()
                Continue
            }
            Local3 = XBYT (XADR (KBUF) + KBHD)
            KBHD = (KBHD + One) & 127
            If (Local3 == 0x0A)
            {
                PUTS ("")
                If (Local2) { PUTS ("Input line too long") }
                Else { SHCM (Local0, Local1) }
                Local1 = Zero
                Local2 = Zero
                PUTT ("asl> ")
            }
            ElseIf (Local3 == 8)
            {
                If (Local1 && !Local2)
                {
                    Decrement (Local1)
                    KERS ()
                }
            }
            ElseIf (Local3 >= 0x20 && Local3 <= 0x7E)
            {
                If (Local1 == SizeOf (SHBF)) { Local2 = One }
                Else
                {
                    XSTB (Local0 + Local1, Local3)
                    Increment (Local1)
                    PUTC (Local3)
                }
            }
            XSUL ()
        }
    }

    Name (XINI, Buffer () { "bin/xorg-probe" })

    Method (KERN, 6, NotSerialized)
    {
        // Boot handoff words in the order supplied by _start.
        HHDO = XVWD (Arg5, Ones)
        IVEC = XVWD (Arg5 + 8, Ones)
        SYEA = XVWD (Arg5 + 16, Ones)
        TEXA = XVWD (Arg5 + 24, Ones)
        TSTA = XVWD (Arg5 + 32, Ones)
        SMTA = XVWD (Arg5 + 40, Ones)

        IENA = Zero
        LINE = 0x80
        DATA = One
        IENA = Zero
        LINE = 0x03
        FIFO = 0xC7
        MODE = 0x0B
        FINI ()
        PUTS ("ASL kernel booted")
        SGDT ()
        PUTS ("ASL GDT loaded")
        SIDT ()
        PUTS ("ASL IDT loaded with 256 gates")
        XSMP (XADR (GDTA), XADR (IDTA), XADR (TSSA) + 4, SYEA)
        PNUM ("SMP CPUs online=0x", XCPU ())
        PUTS ("")
        XBRK ()
        PUTS ("ASL resumed after int3")
        PMAP ()
        If (PTST ()) { PUTS ("ASL page allocator ready") }
        Else { PUTS ("ASL page allocator test failed") }
        If (VTST ()) { PUTS ("ASL virtual page mapper ready") }
        Else
        {
            PUTS ("ASL virtual page mapper test failed")
            Return (Zero)
        }
        If (VRTS ()) { PUTS ("ASL virtual range allocator ready") }
        Else { PUTS ("ASL virtual range allocator test failed") }
        ACPI (Arg0)
        If (TRDY)
        {
            While (TICK < 100) { TACK (XWAI (Zero)) }
            PUTS ("LAPIC tick counter reached 100")
            // Uncomment to run the 32-task scheduler test before userspace.
            // If (!STST ())
            // {
            //     PUTS ("Round-robin scheduler test failed")
            //     Return (Zero)
            // }
            // PUTS ("Round-robin scheduler preempted and reaped 32 tasks")
            SYIN ()
            VROT = VNOD (Zero, Zero, Zero, 4)
            If (!VROT) { Return (Zero) }
            If (!RFIN (Arg1, Arg2)) { PUTS ("Invalid initramfs") }
            Local0 = VNOD (VROT, XADR (DEVN), SizeOf (DEVN), 4)
            If (Local0)
            {
                NULD = VNOD (Local0, XADR (NULN), SizeOf (NULN), 0)
                If (NULD) { XSTQ (NULD + VNMD, 0x21B6) }
                RNDD = VNOD (Local0, XADR (RNDN), SizeOf (RNDN), 0)
                If (RNDD) { XSTQ (RNDD + VNMD, 0x21B6) }
                URND = VNOD (Local0, XADR (URNN), SizeOf (URNN), 0)
                If (URND) { XSTQ (URND + VNMD, 0x21B6) }
                ZROD = VNOD (Local0, XADR (ZRON), SizeOf (ZRON), 0)
                If (ZROD) { XSTQ (ZROD + VNMD, 0x21B6) }
                VNOD (Local0, XADR (FBNM), SizeOf (FBNM), 12)
                KSND = VNOD (Local0, XADR (KSNM), SizeOf (KSNM), 2)
                MSND = VNOD (Local0, XADR (MSNM), SizeOf (MSNM), 2)
            }
            If (!PCIN ()) { Return (Zero) }
            NVIN ()
            GPIN ()
            Local2 = Zero
            If (FSIN () && !XBYT (Arg3))
            {
                Local2 = VWAL (VROT, XADR (XINI), SizeOf (XINI) - One)
                If (Local2 >= Zero - 4095)
                {
                    PUTS ("Desktop init missing from ext4")
                    Return (Zero)
                }
                Arg3 = XADR (XINI) + 4 // Skip bin/ for the process name
            }
            UPNM = Arg3
            Local0 = Arg4
            If (Local0)
            {
                If (SHMT (Local0, 5, "init:"))
                {
                    Local0 += 5
                    UPID = Zero
                    KCAN = One
                }
            }
            XSGO ()
            If (XCPU () > One)
            {
                Local3 = SMPT ()
                XSLK ()
                If (Local3) { PUTS ("SMP tasks ran simultaneously on multiple CPUs") }
                Else { PUTS ("SMP parallel scheduler test failed") }
                XSUL ()
            }
            XSLK ()
            If (!USPN (Local0, Local2)) { PUTS ("Userspace module load failed") }
            XSUL ()
            While (One)
            {
                XSLK ()
                Local1 = SACT || SQHD || KRHD || SLHD || PLHD || SKWH || DKWH
                XSUL ()
                If (!Local1) { Break }
                XSTP ()
            }
            XSLK ()
            If (KCAN)
            {
                KCAN = Zero
                KBHD = KBTL
                KEND = KBTL
            }
            XSUL ()
            If (KRDY)
            {
                SHLL ()
            }
            While (One) { XSTP () }
        }
        Return (Zero)
    }
}
