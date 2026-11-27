# `pminub` -- **P**acked **Min**imum of **U**nsigned **B**yte Integers

[PMINUB/PMINUW -- Minimum of Packed Unsigned Integers](sdm/pminub.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                          |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------- |
| `NP 0F DA /r` | `PMINUB mm1, mm2/m64`    | SSE   | Compare unsigned byte integers in mm2/m64 and mm1 and returns minimum values.                        |
| `66 0F DA /r` | `PMINUB xmm1, xmm2/m128` | SSE2  | Compare packed unsigned byte integers in xmm1 and xmm2/m128 and store packed minimum values in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's title, "Minimum of Packed Unsigned Integers", with "packed" first, where
the mnemonic puts its `p`, and the byte size its rows give.

For `pminub xmm1, xmm2`, the low four bytes, byte 0 on the right:

```
byte               3       2       1       0
xmm1             255     128       3       0
xmm2               1     127       3       9
            --------------------------------
xmm1               1     127       3       0
```

Read as signed bytes, 255 is -1 and 128 is -128, and [`pminsb`](pminsb.md) would return those
two in place of 1 and 127.

## Related

- [`vpminub`](vpminub.md) -- the VEX and EVEX forms.
- [`pmaxub`](pmaxub.md) -- the maximum.
- [`pminsb`](pminsb.md) -- the signed counterpart.
- [`pminuw`](pminuw.md) -- the word size.
