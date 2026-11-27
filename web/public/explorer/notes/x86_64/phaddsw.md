# `phaddsw` -- **P**acked **H**orizontal **Add** and **S**aturate **W**ords

[PHADDSW -- Packed Horizontal Add and Saturate](sdm/phaddsw.md)

## Opcodes

| Opcode           | Instruction               | CPUID | Description                                                               |
| ---------------- | ------------------------- | ----- | ------------------------------------------------------------------------- |
| `NP 0F 38 03 /r` | `PHADDSW mm1, mm2/m64`    | SSSE3 | Add 16-bit signed integers horizontally, pack saturated integers to mm1.  |
| `66 0F 38 03 /r` | `PHADDSW xmm1, xmm2/m128` | SSSE3 | Add 16-bit signed integers horizontally, pack saturated integers to xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The entry title gives the name up to the S; the W is the 16-bit words it adds, as in
[`phaddw`](phaddw.md), which the SDM's Appendix B calls Packed Horizontal Add Words.

Each result word is the sum of a pair of neighbouring words, clamped to the signed word range. For
`phaddsw xmm1, xmm2`, word 0 on the right:

```
word               7       6       5       4       3       2       1       0
xmm1               8       7       6       5       4       3       2       1
xmm2           32767       1      60      50      40      30      20      10
            ----------------------------------------------------------------
xmm1           32767     110      70      30      15      11       7       3
```

The pairs of `xmm1` fill words 0 to 3 and the pairs of `xmm2` fill words 4 to 7. Word 7 is
32767 + 1, which saturates at 32767.

## Related

- [`vphaddsw`](vphaddsw.md) -- the VEX form.
- [`phaddw`](phaddw.md) -- wraps the sums.
- [`phsubsw`](phsubsw.md) -- subtracts horizontally with saturation.
- [`paddsw`](paddsw.md) -- adds element by element with saturation.
