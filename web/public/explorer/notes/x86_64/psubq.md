# `psubq` -- **P**acked **Sub**tract of **Q**uadword Integers

[PSUBQ -- Subtract Packed Quadword Integers](sdm/psubq.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                |
| ------------- | ----------------------- | ----- | ---------------------------------------------------------- |
| `NP 0F FB /r` | `PSUBQ mm1, mm2/m64`    | SSE2  | Subtract quadword integer in mm1 from mm2 /m64.            |
| `66 0F FB /r` | `PSUBQ xmm1, xmm2/m128` | SSE2  | Subtract packed quadword integers in xmm1 from xmm2 /m128. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's title, "Subtract Packed Quadword Integers", with "packed" first, where the
mnemonic puts its `p`.

The SDM's Operation subtracts the source from the destination: `DEST := DEST - SRC`. For
`psubq xmm1, xmm2`, in hex, quadword 0 on the right:

```
qword                          1                   0
xmm1            0000000000000000    0000000100000000
xmm2            0000000000000001    0000000000000001
            ----------------------------------------
xmm1            ffffffffffffffff    00000000ffffffff
```

In quadword 0 the borrow reaches across bit 32, inside the same quadword. Quadword 1 wraps
below 0 to all ones.

## Related

- [`vpsubq`](vpsubq.md) -- the VEX and EVEX forms.
- [`psubd`](psubd.md) -- subtracts packed doublewords.
- [`paddq`](paddq.md) -- adds packed quadwords.
