# `palignr` -- **P**acked **Align** **R**ight

[PALIGNR -- Packed Align Right](sdm/palignr.md)

## Opcodes

| Opcode              | Instruction                     | CPUID | Description                                                                                                                        |
| ------------------- | ------------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 3A 0F /r ib` | `PALIGNR mm1, mm2/m64, imm8`    | SSSE3 | Concatenate destination and source operands, extract byte-aligned result shifted to the right by constant value in imm8 into mm1.  |
| `66 0F 3A 0F /r ib` | `PALIGNR xmm1, xmm2/m128, imm8` | SSSE3 | Concatenate destination and source operands, extract byte-aligned result shifted to the right by constant value in imm8 into xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The destination forms the high half of the composite and the source the low half, so a shift of
`n` bytes yields the source's bytes from `n` upward followed by the destination's low bytes.

For `palignr xmm1, xmm2, 5`, byte 0 on the right:

```
byte    15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
xmm1   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
xmm2   b15 b14 b13 b12 b11 b10  b9  b8  b7  b6  b5  b4  b3  b2  b1  b0
      ----------------------------------------------------------------
xmm1    a4  a3  a2  a1  a0 b15 b14 b13 b12 b11 b10  b9  b8  b7  b6  b5
```

The 32 bytes of `xmm1` above `xmm2` shift right by 5 bytes and the low 16 stay: b0 to b4 drop
off the bottom, and a5 to a15 don't reach the result.

## Related

- [`vpalignr`](vpalignr.md) -- the VEX form.
- [`psrldq`](psrldq.md) -- shifts one register right by bytes.
- [`pshufb`](pshufb.md) -- rearranges bytes by an index vector.
