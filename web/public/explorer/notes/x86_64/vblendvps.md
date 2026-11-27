# `vblendvps` -- **V**EX-Encoded **Blend**, **V**ariable, of **P**acked **S**ingle Precision Floating-Point Values

[BLENDVPS -- Variable Blend Packed Single Precision Floating-Point Values](sdm/blendvps.md)

## Opcodes

| Opcode                          | Instruction                             | CPUID | Description                                                                                                                                        |
| ------------------------------- | --------------------------------------- | ----- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 4A /r /is4` | `VBLENDVPS xmm1, xmm2, xmm3/m128, xmm4` | AVX   | Conditionally copy single precision floating-point values from xmm2 or xmm3/m128 to xmm1, based on mask bits in the specified mask operand, xmm4.  |
| `VEX.256.66.0F3A.W0 4A /r /is4` | `VBLENDVPS ymm1, ymm2, ymm3/m256, ymm4` | AVX   | Conditionally copy single precision floating-point values from ymm2 or ymm3/m256 to ymm1, based on mask bits in the specified mask register, ymm4. |

The entry title, "Variable Blend Packed Single Precision Floating-Point Values", names the
instruction, with "variable" after "blend" in the mnemonic, and the `V` in front stands for its VEX
prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The mask bits are the most significant bit of each dword of the mask register, and the VEX forms
encode that register in bits 7:4 of the immediate byte.
For `vblendvps ymm1, ymm2, ymm3, ymm4` with `ymm4` in hex, lane 0 on the right:

```
lane                 7         6         5         4         3         2         1         0
ymm4          3f800000  bf800000  c0000000  00000001  00000000  ffffffff  7fffffff  80000000
sign bit             0         1         1         0         0         1         0         1
ymm2                a7        a6        a5        a4        a3        a2        a1        a0
ymm3                b7        b6        b5        b4        b3        b2        b1        b0
            --------------------------------------------------------------------------------
ymm1                a7        b6        b5        a4        a3        b2        a1        b0
```

A set bit takes the lane from `ymm3`, a clear one from `ymm2`. Read as floats, `bf800000` is -1.0
and `3f800000` is 1.0: a negative lane selects.

## Related

- [`blendvps`](blendvps.md) -- the legacy SSE4.1 form, with the mask in XMM0.
- [`vblendps`](vblendps.md) -- takes the mask from an immediate.
- [`vblendvpd`](vblendvpd.md) -- the double precision form.
- [`vpblendvb`](vpblendvb.md) -- blends bytes.
