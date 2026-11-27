# `vblendvpd` -- **V**EX-Encoded **Blend**, **V**ariable, of **P**acked **D**ouble Precision Floating-Point Values

[BLENDVPD -- Variable Blend Packed Double Precision Floating-Point Values](sdm/blendvpd.md)

## Opcodes

| Opcode                          | Instruction                             | CPUID | Description                                                                                                                             |
| ------------------------------- | --------------------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 4B /r /is4` | `VBLENDVPD xmm1, xmm2, xmm3/m128, xmm4` | AVX   | Conditionally copy double precision floating-point values from xmm2 or xmm3/m128 to xmm1, based on mask bits in the mask operand, xmm4. |
| `VEX.256.66.0F3A.W0 4B /r /is4` | `VBLENDVPD ymm1, ymm2, ymm3/m256, ymm4` | AVX   | Conditionally copy double precision floating-point values from ymm2 or ymm3/m256 to ymm1, based on mask bits in the mask operand, ymm4. |

The entry title, "Variable Blend Packed Double Precision Floating-Point Values", names the
instruction, with "variable" after "blend" in the mnemonic, and the `V` in front stands for its VEX
prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The mask bits are the most significant bit of each quadword of the mask register, and the VEX
forms encode that register in bits 7:4 of the immediate byte.
For `vblendvpd ymm1, ymm2, ymm3, ymm4` with `ymm4` in hex, lane 0 on the right:

```
lane                         3                 2                 1                 0
ymm4          3ff0000000000000  bff0000000000000  7fffffffffffffff  8000000000000000
sign bit                     0                 1                 0                 1
ymm2                        a3                a2                a1                a0
ymm3                        b3                b2                b1                b0
            ------------------------------------------------------------------------
ymm1                        a3                b2                a1                b0
```

A set bit takes the lane from `ymm3`, a clear one from `ymm2`. Read as doubles,
`bff0000000000000` is -1.0 and `3ff0000000000000` is 1.0: a negative lane selects.

## Related

- [`blendvpd`](blendvpd.md) -- the legacy SSE4.1 form, with the mask in XMM0.
- [`vblendpd`](vblendpd.md) -- takes the mask from an immediate.
- [`vblendvps`](vblendvps.md) -- the single precision form.
- [`vpblendvb`](vpblendvb.md) -- blends bytes.
