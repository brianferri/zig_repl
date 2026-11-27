# `phsubsw` -- **P**acked **H**orizontal **Sub**tract and **S**aturate **W**ords

[PHSUBSW -- Packed Horizontal Subtract and Saturate](sdm/phsubsw.md)

## Opcodes

| Opcode           | Instruction               | CPUID | Description                                                                   |
| ---------------- | ------------------------- | ----- | ----------------------------------------------------------------------------- |
| `NP 0F 38 07 /r` | `PHSUBSW mm1, mm2/m64`    | SSSE3 | Subtract 16-bit signed integer horizontally, pack saturated integers to mm1.  |
| `66 0F 38 07 /r` | `PHSUBSW xmm1, xmm2/m128` | SSSE3 | Subtract 16-bit signed integer horizontally, pack saturated integers to xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The entry title gives the name up to the S; the W is the 16-bit words it subtracts, as in
[`phsubw`](phsubw.md), which the SDM's Appendix B calls Packed Horizontal Subtract Words.

Each result word is the lower word of a neighbouring pair minus the upper one, clamped to the
signed word range. For `phsubsw xmm1, xmm2`, word 0 on the right:

```
word               7       6       5       4       3       2       1       0
xmm1               1       8       2       6       3       4       4       2
xmm2               1  -32768       5      50       4      40       3      30
            ----------------------------------------------------------------
xmm1          -32768      45      36      27       7       4       1      -2
```

The pairs of `xmm1` fill words 0 to 3 and the pairs of `xmm2` fill words 4 to 7: word 0 is
2 - 4. Word 7 is -32768 - 1, which saturates at -32768.

## Related

- [`vphsubsw`](vphsubsw.md) -- the VEX form.
- [`phsubw`](phsubw.md) -- wraps the differences.
- [`phaddsw`](phaddsw.md) -- adds horizontally with saturation.
- [`psubsw`](psubsw.md) -- subtracts element by element with saturation.
