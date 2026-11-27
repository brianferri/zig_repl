# `pextrw` -- **Extr**act **W**ord

[PEXTRW -- Extract Word](sdm/pextrw.md)

## Opcodes

| Opcode              | Instruction                 | CPUID  | Description                                                                                                                                     |
| ------------------- | --------------------------- | ------ | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F C5 /r ib`    | `PEXTRW reg, mm, imm8`      | SSE    | Extract the word specified by imm8 from mm and move it to reg, bits 15-0. The upper bits of r32 or r64 is zeroed.                               |
| `66 0F C5 /r ib`    | `PEXTRW reg, xmm, imm8`     | SSE2   | Extract the word specified by imm8 from xmm and move it to reg, bits 15-0. The upper bits of r32 or r64 is zeroed.                              |
| `66 0F 3A 15 /r ib` | `PEXTRW reg/m16, xmm, imm8` | SSE4_1 | Extract the word specified by imm8 from xmm and copy it to lowest 16 bits of reg or m16. Zero-extend the result in the destination, r32 or r64. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The SDM doesn't spell out the `p` in `pextrw`.

The low three bits of the immediate pick the word (two bits for `mm`). For
`pextrw reg, xmm, 5` with a 32-bit `reg`, word 0 on the right:

```
element        7   6   5   4   3   2   1   0
xmm           a7  a6  a5  a4  a3  a2  a1  a0
            --------------------------------
r32                                    0  a5
```

Word 5 lands in bits 15:0 and the bits above it are zeroed.

## Related

- [`vpextrw`](vpextrw.md) -- the VEX and EVEX forms.
- [`pinsrw`](pinsrw.md) -- inserts a word.
- [`pextrb`](pextrb.md), [`pextrd`](pextrd.md), [`pextrq`](pextrq.md) -- extract a byte,
  doubleword or quadword.
