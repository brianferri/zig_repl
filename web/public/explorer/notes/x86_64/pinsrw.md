# `pinsrw` -- **Ins**e**r**t **W**ord

[PINSRW -- Insert Word](sdm/pinsrw.md)

## Opcodes

| Opcode           | Instruction                 | CPUID | Description                                                                              |
| ---------------- | --------------------------- | ----- | ---------------------------------------------------------------------------------------- |
| `NP 0F C4 /r ib` | `PINSRW mm, r32/m16, imm8`  | SSE   | Insert the low word from r32 or from m16 into mm at the word position specified by imm8. |
| `66 0F C4 /r ib` | `PINSRW xmm, r32/m16, imm8` | SSE2  | Move the low word of r32 or from m16 into xmm at the word position specified by imm8.    |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The SDM doesn't spell out the `p` in `pinsrw`.

The low three bits of the immediate pick the word to replace (two bits for `mm`). For
`pinsrw xmm, r32, 3`, word 0 on the right:

```
element        7   6   5   4   3   2   1   0
xmm           a7  a6  a5  a4  a3  a2  a1  a0
r32                                   r1  r0
            --------------------------------
xmm           a7  a6  a5  a4  r0  a2  a1  a0
```

Only the low word of `r32` is read, and the other seven words of `xmm` stay as they were.

## Related

- [`vpinsrw`](vpinsrw.md) -- the VEX and EVEX forms.
- [`pextrw`](pextrw.md) -- extracts a word.
- [`pinsrb`](pinsrb.md), [`pinsrd`](pinsrd.md), [`pinsrq`](pinsrq.md) -- insert a byte,
  doubleword or quadword.
