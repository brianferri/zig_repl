# `vmovmskpd` -- **V**EX-Encoded Extract Sign **M**a**sk** of **P**acked **D**ouble Precision Floating-Point Values

[MOVMSKPD -- Extract Packed Double Precision Floating-Point Sign Mask](sdm/movmskpd.md)

| Opcode                    | Instruction           | CPUID | Description                                                                                  |
| ------------------------- | --------------------- | ----- | -------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 50 /r` | `VMOVMSKPD reg, xmm2` | AVX   | Extract 2-bit sign mask from xmm2 and store in reg. The upper bits of r32 or r64 are zeroed. |
| `VEX.256.66.0F.WIG 50 /r` | `VMOVMSKPD reg, ymm2` | AVX   | Extract 4-bit sign mask from ymm2 and store in reg. The upper bits of r32 or r64 are zeroed. |

The entry title names the instruction; the SDM doesn't spell out the `MOV` of the name. The `V`
stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic
is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit `i` of the mask is the sign bit of element `i`; the bits above the mask are zero.

For `vmovmskpd eax, ymm2`, lane 0 on the right, with bit i of eax under lane i:

```
lane        3      2      1      0
ymm2        1   -0.0     -3    0.5
      ----------------------------
eax         0      1      1      0
```

Bit i of eax is the sign bit of lane i, and bits 31:4 are zeroed: eax = 0110b = 6. -0.0 has its sign
bit set.

## Related

- [`movmskpd`](movmskpd.md) -- the legacy SSE2 form.
- [`vmovmskps`](vmovmskps.md) -- the sign mask of single precision values.
- [`vpmovmskb`](vpmovmskb.md) -- the mask of the bytes' most significant bits.
- [`vtestpd`](vtestpd.md) -- tests the sign bits and sets flags.
