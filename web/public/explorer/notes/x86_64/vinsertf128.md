# `vinsertf128` -- **V**EX-Encoded **Insert** Packed **F**loating-Point Values, **128** Bits

[VINSERTF128/VINSERTF32x4/VINSERTF64x2/VINSERTF32x8/VINSERTF64x4 -- Insert Packed
Floating-Point Values](sdm/vinsertf128.md)

## Opcodes

| Opcode                        | Instruction                               | CPUID | Description                                                                                                  |
| ----------------------------- | ----------------------------------------- | ----- | ------------------------------------------------------------------------------------------------------------ |
| `VEX.256.66.0F3A.W0 18 /r ib` | `VINSERTF128 ymm1, ymm2, xmm3/m128, imm8` | AVX   | Insert 128 bits of packed floating-point values from xmm3/m128 and the remaining values from ymm2 into ymm1. |

The entry title names the instruction, its row's description ("Insert 128 bits of packed
floating-point values") gives the `128`, and the `V` stands for its VEX prefix: "If the VEX prefix
is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit 0 of the immediate picks which half of the result receives `xmm3`. For
`vinsertf128 ymm1, ymm2, xmm3, 1`, drawn as doublewords with doubleword 0 on the right:

```
dword          7   6   5   4   3   2   1   0
ymm2          a7  a6  a5  a4  a3  a2  a1  a0
xmm3                          b3  b2  b1  b0
            --------------------------------
ymm1          b3  b2  b1  b0  a3  a2  a1  a0
```

The low half comes from `ymm2`; with an immediate of 0, `xmm3` lands low and the high half comes
from `ymm2`.

## Related

- [`vextractf128`](vextractf128.md) -- extracts 128 bits of packed floating-point values.
- [`vinserti128`](vinserti128.md) -- inserts 128 bits of packed integer values.
- [`vinsertps`](vinsertps.md) -- inserts one single precision value.
- [`vperm2f128`](vperm2f128.md) -- permutes 128-bit floating-point fields.
- [`vbroadcastf128`](vbroadcastf128.md) -- loads 128 bits into both halves of a YMM register.
