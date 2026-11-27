# `vunpckhps` -- **V**EX-Encoded **Unp**a**ck** and Interleave **H**igh **P**acked **S**ingle Precision Floating-Point Values

[UNPCKHPS -- Unpack and Interleave High Packed Single Precision Floating-Point
Values](sdm/unpckhps.md)

## Opcodes

| Opcode                 | Instruction                                       | CPUID                             | Description                                                                                                                                                        |
| ---------------------- | ------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.0F.WIG 15 /r` | `VUNPCKHPS xmm1, xmm2, xmm3/m128`                 | AVX                               | Unpacks and Interleaves single precision floating-point values from high quadwords of xmm2 and xmm3/m128.                                                          |
| `VEX.256.0F.WIG 15 /r` | `VUNPCKHPS ymm1, ymm2, ymm3/m256`                 | AVX                               | Unpacks and Interleaves single precision floating-point values from high quadwords of ymm2 and ymm3/m256.                                                          |
| `EVEX.128.0F.W0 15 /r` | `VUNPCKHPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Unpacks and Interleaves single precision floating-point values from high quadwords of xmm2 and xmm3/m128/m32bcst and write result to xmm1 subject to writemask k1. |
| `EVEX.256.0F.W0 15 /r` | `VUNPCKHPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Unpacks and Interleaves single precision floating-point values from high quadwords of ymm2 and ymm3/m256/m32bcst and write result to ymm1 subject to writemask k1. |
| `EVEX.512.0F.W0 15 /r` | `VUNPCKHPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Unpacks and Interleaves single precision floating-point values from high quadwords of zmm2 and zmm3/m512/m32bcst and write result to zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vunpckhps ymm1, ymm2, ymm3`, dword 0 on the right, each 128-bit half interleaves the high
two values of that half of `ymm2` and `ymm3`:

```
dword            7     6     5     4     3     2     1     0
ymm2            a7    a6    a5    a4    a3    a2    a1    a0
ymm3            b7    b6    b5    b4    b3    b2    b1    b0
            ------------------------------------------------
ymm1            b7    a7    b6    a6    b3    a3    b2    a2
```

The high half of the result takes dwords 6 and 7, and the low half dwords 2 and 3.

## Related

- [`unpckhps`](unpckhps.md) -- the legacy SSE form.
- [`vunpcklps`](vunpcklps.md) -- interleaves the low values.
- [`vunpckhpd`](vunpckhpd.md) -- interleaves double precision values.
- [`vpunpckhdq`](vpunpckhdq.md) -- interleaves the high-order doublewords as integers.
