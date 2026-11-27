# `pmaxub` -- **P**acked **Max**imum of **U**nsigned **B**yte Integers

[PMAXUB/PMAXUW -- Maximum of Packed Unsigned Integers](sdm/pmaxub.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                          |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------- |
| `NP 0F DE /r` | `PMAXUB mm1, mm2/m64`    | SSE   | Compare unsigned byte integers in mm2/m64 and mm1 and returns maximum values.                        |
| `66 0F DE /r` | `PMAXUB xmm1, xmm2/m128` | SSE2  | Compare packed unsigned byte integers in xmm1 and xmm2/m128 and store packed maximum values in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's title, "Maximum of Packed Unsigned Integers", with "packed" first, where
the mnemonic puts its `p`, and the byte size its rows give.

For `pmaxub xmm1, xmm2`, the low four bytes, byte 0 on the right:

```
byte               3       2       1       0
xmm1             255     128       3       0
xmm2               1     127       3       9
            --------------------------------
xmm1             255     128       3       9
```

Read as signed bytes, 255 is -1 and 128 is -128, and [`pmaxsb`](pmaxsb.md) would return 1 and
127 in those lanes.

## Related

- [`vpmaxub`](vpmaxub.md) -- the VEX and EVEX forms.
- [`pminub`](pminub.md) -- the minimum.
- [`pmaxsb`](pmaxsb.md) -- the signed counterpart.
- [`pmaxuw`](pmaxuw.md) -- the word size.
