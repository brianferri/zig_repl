# `vextractf128` -- **V**EX-Encoded **Extract** Packed **F**loating-Point Values, **128** Bits

[VEXTRACTF128/VEXTRACTF32x4/VEXTRACTF64x2/VEXTRACTF32x8/VEXTRACTF64x4 -- Extract Packed
Floating-Point Values](sdm/vextractf128.md)

## Opcodes

| Opcode                        | Instruction                          | CPUID | Description                                                                                |
| ----------------------------- | ------------------------------------ | ----- | ------------------------------------------------------------------------------------------ |
| `VEX.256.66.0F3A.W0 19 /r ib` | `VEXTRACTF128 xmm1/m128, ymm2, imm8` | AVX   | Extract 128 bits of packed floating-point values from ymm2 and store results in xmm1/m128. |

The entry title names the instruction, its row's description ("Extract 128 bits of packed
floating-point values") gives the `128`, and the `V` stands for its VEX prefix: "If the VEX prefix
is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit 0 of the immediate picks the low or high half of `ymm2`. For `vextractf128 xmm1, ymm2, 1`,
drawn as doublewords with doubleword 0 on the right:

```
dword          7   6   5   4   3   2   1   0
ymm2          a7  a6  a5  a4  a3  a2  a1  a0
            --------------------------------
xmm1                          a7  a6  a5  a4
```

With a register destination, bits 128 and up of the full register are zeroed.

## Related

- [`vinsertf128`](vinsertf128.md) -- inserts 128 bits of packed floating-point values.
- [`vextracti128`](vextracti128.md) -- extracts 128 bits of packed integer values.
- [`vextractps`](vextractps.md) -- extracts one single precision value.
- [`vperm2f128`](vperm2f128.md) -- permutes 128-bit floating-point fields.
