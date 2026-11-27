# `vinserti128` -- **V**EX **Insert** **I**nteger **128** Bits

[VINSERTI128/VINSERTI32x4/VINSERTI64x2/VINSERTI32x8/VINSERTI64x4 -- Insert Packed
Integer Values](sdm/vinserti128.md)

## Opcodes

| Opcode                        | Instruction                               | CPUID | Description                                                                                  |
| ----------------------------- | ----------------------------------------- | ----- | -------------------------------------------------------------------------------------------- |
| `VEX.256.66.0F3A.W0 38 /r ib` | `VINSERTI128 ymm1, ymm2, xmm3/m128, imm8` | AVX2  | Insert 128 bits of integer data from xmm3/m128 and the remaining values from ymm2 into ymm1. |

The name follows the opcode-table description. The `V` stands for the VEX prefix: "If the VEX prefix
is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit 0 of the immediate picks which half of the result receives the inserted 128 bits. For
`vinserti128 ymm1, ymm2, xmm3, 0`, drawn as quadwords with quadword 0 on the right:

```
quadword       3   2   1   0
ymm2          a3  a2  a1  a0
xmm3                  b1  b0
            ----------------
ymm1          a3  a2  b1  b0
```

The high half comes from `ymm2`; with an immediate of 1, `xmm3` lands in the high half.

## Related

- [`vextracti128`](vextracti128.md) -- extracts 128 bits.
- [`vinsertf128`](vinsertf128.md) -- the floating-point version.
- [`vbroadcasti128`](vbroadcasti128.md) -- copies 128 bits into both halves.
