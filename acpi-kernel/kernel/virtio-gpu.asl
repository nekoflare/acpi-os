    // virtio-gpu (PCI 1af4:1050, virtio-vga or virtio-gpu-pci) on the modern
    // transport. Phase T bring-up only: both queues and GET_DISPLAY_INFO.
    // The display stays on the firmware framebuffer until SET_SCANOUT.
    Name (GPDV, Zero) // modern device page, zero while no device is ready
    Name (GPCM, Zero) // command page: request at 0, response at 0x800
    Name (GPVA, 0xFFFFFF0000210000) // 16 pages of capability mappings
    Name (GPSW, Zero) // scanout 0 width and height from GET_DISPLAY_INFO
    Name (GPSH, Zero)

    Method (GPFL, 1, NotSerialized)
    {
        PUTT ("virtio-gpu: ")
        PUTS (Arg0)
        If (GPDV) { VMFL (GPDV) }
        GPDV = Zero
        Return (Zero)
    }

    // Send the Arg0-byte request in the command page and wait for a response
    // of up to Arg1 bytes. Returns the response type, or zero.
    Method (GPRQ, 2, NotSerialized)
    {
        Local0 = GPCM - HHDO
        Local1 = VQRQ (GPDV, Zero, Local0, Arg0, Local0 + 0x800, Arg1, 1000000)
        If (Local1 == Ones || Local1 < 24) { Return (Zero) }
        Return (XLDD (GPCM + 0x800))
    }

    Method (GPIN, 0, NotSerialized)
    {
        Local0 = PCFD (0x10501AF4)
        If (!Local0) { Return (Zero) }
        GPDV = VMOD (Local0, GPVA)
        If (!GPDV) { Return (GPFL ("no modern virtio capabilities")) }
        Local1 = VMIN (GPDV, Zero) // no VIRGL, no EDID yet
        If (!Local1) { Return (GPFL ("feature negotiation failed")) }
        If (!VQSM (GPDV, Zero)) { Return (GPFL ("controlq setup failed")) }
        Local2 = XLDQ (GPDV + VMQB + VMQS)
        If (!VQSM (GPDV, One)) { Return (GPFL ("cursorq setup failed")) }
        Local3 = XLDQ (GPDV + VMQB + VMQL + VMQS)
        If (!VMOK (GPDV)) { Return (GPFL ("device needs reset")) }
        Local4 = PALC ()
        If (!Local4) { Return (GPFL ("no command page")) }
        GPCM = Local4 + HHDO
        XCLR (GPCM)
        Local5 = XLDQ (GPDV + VMDC)
        Local6 = XLDD (Local5 + 8) // num_scanouts
        XSTD (GPCM, 0x100) // GET_DISPLAY_INFO
        If (GPRQ (24, 24 + 16 * 24) != 0x1101)
        {
            Return (GPFL ("GET_DISPLAY_INFO failed"))
        }
        // pmodes[0]: rect x, y, width, height, then enabled and flags.
        GPSW = XLDD (GPCM + 0x800 + 24 + 8)
        GPSH = XLDD (GPCM + 0x800 + 24 + 12)
        Local7 = XLDD (GPCM + 0x800 + 24 + 16)
        PUTT ("virtio-gpu modern features=0x")
        PHEX (Local1)
        PNUM (" controlq=0x", Local2)
        PNUM (" cursorq=0x", Local3)
        PNUM (" scanouts=0x", Local6)
        PNUM (" scanout0_width=0x", GPSW)
        PNUM (" height=0x", GPSH)
        PNUM (" enabled=0x", Local7)
        PUTS ("")
        Return (One)
    }
