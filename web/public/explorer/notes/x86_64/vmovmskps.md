# `vmovmskps` -- **V**EX-Encoded Extract Sign **M**a**sk** of **P**acked **S**ingle Precision Floating-Point Values

[MOVMSKPS -- Extract Packed Single Precision Floating-Point Sign Mask](sdm/movmskps.md)

| Opcode                 | Instruction           | CPUID | Description                                                                                  |
| ---------------------- | --------------------- | ----- | -------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 50 /r` | `VMOVMSKPS reg, xmm2` | AVX   | Extract 4-bit sign mask from xmm2 and store in reg. The upper bits of r32 or r64 are zeroed. |
| `VEX.256.0F.WIG 50 /r` | `VMOVMSKPS reg, ymm2` | AVX   | Extract 8-bit sign mask from ymm2 and store in reg. The upper bits of r32 or r64 are zeroed. |

The entry title names the instruction; the SDM doesn't spell out the `MOV` of the name. The `V`
stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic
is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit `i` of the mask is the sign bit of element `i`; the bits above the mask are zero.

For `vmovmskps eax, ymm2`, lane 0 on the right, with bit i of eax under lane i:

```
lane        7      6      5      4      3      2      1      0
ymm2       -1      2   -0.0      4   -5.5      6      7     -8
      --------------------------------------------------------
eax         1      0      1      0      1      0      0      1
```

Bit i of eax is the sign bit of lane i, and bits 31:8 are zeroed: eax = 10101001b = 169. -0.0 has
its sign bit set.

## Related

- [`movmskps`](movmskps.md) -- the legacy SSE form.
- [`vmovmskpd`](vmovmskpd.md) -- the sign mask of double precision values.
- [`vpmovmskb`](vpmovmskb.md) -- the mask of the bytes' most significant bits.
- [`vtestps`](vtestps.md) -- tests the sign bits and sets flags.
