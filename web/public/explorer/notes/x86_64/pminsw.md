# `pminsw` -- **P**acked **Min**imum of **S**igned **W**ord Integers

[PMINSB/PMINSW -- Minimum of Packed Signed Integers](sdm/pminsb.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                        |
| ------------- | ------------------------ | ----- | -------------------------------------------------------------------------------------------------- |
| `NP 0F EA /r` | `PMINSW mm1, mm2/m64`    | SSE   | Compare signed word integers in mm2/m64 and mm1 and return minimum values.                         |
| `66 0F EA /r` | `PMINSW xmm1, xmm2/m128` | SSE2  | Compare packed signed word integers in xmm2/m128 and xmm1 and store packed minimum values in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's title, "Minimum of Packed Signed Integers", with "packed" first, where
the mnemonic puts its `p`, and the word size its rows give.

For `pminsw xmm1, xmm2`, the low four words, word 0 on the right:

```
word               3       2       1       0
xmm1              -1     300  -32768       5
xmm2               1    -300   32767       5
            --------------------------------
xmm1              -1    -300  -32768       5
```

Word 3 of `xmm1` contains the bits `ffff`. Read as signed it is -1 and wins over 1;
[`pminuw`](pminuw.md) reads the same bits as 65535 and returns the 1.

## Related

- [`vpminsw`](vpminsw.md) -- the VEX and EVEX forms.
- [`pmaxsw`](pmaxsw.md) -- the maximum.
- [`pminuw`](pminuw.md) -- the unsigned counterpart.
- [`pminsb`](pminsb.md), [`pminsd`](pminsd.md) -- the byte and doubleword sizes.
