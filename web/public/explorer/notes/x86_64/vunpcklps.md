# `vunpcklps` -- **V**EX-Encoded **Unp**a**ck** and Interleave **L**ow **P**acked **S**ingle Precision Floating-Point Values

[UNPCKLPS -- Unpack and Interleave Low Packed Single Precision Floating-Point
Values](sdm/unpcklps.md)

## Opcodes

| Opcode                 | Instruction                                       | CPUID                             | Description                                                                                                                                                        |
| ---------------------- | ------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.0F.WIG 14 /r` | `VUNPCKLPS xmm1,xmm2, xmm3/m128`                  | AVX                               | Unpacks and Interleaves single precision floating-point values from low quadwords of xmm2 and xmm3/m128.                                                           |
| `VEX.256.0F.WIG 14 /r` | `VUNPCKLPS ymm1,ymm2,ymm3/m256`                   | AVX                               | Unpacks and Interleaves single precision floating-point values from low quadwords of ymm2 and ymm3/m256.                                                           |
| `EVEX.128.0F.W0 14 /r` | `VUNPCKLPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Unpacks and Interleaves single precision floating-point values from low quadwords of xmm2 and xmm3/mem and write result to xmm1 subject to write mask k1.          |
| `EVEX.256.0F.W0 14 /r` | `VUNPCKLPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Unpacks and Interleaves single precision floating-point values from low quadwords of ymm2 and ymm3/mem and write result to ymm1 subject to write mask k1.          |
| `EVEX.512.0F.W0 14 /r` | `VUNPCKLPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Unpacks and Interleaves single precision floating-point values from low quadwords of zmm2 and zmm3/m512/m32bcst and write result to zmm1 subject to write mask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vunpcklps ymm1, ymm2, ymm3`, dword 0 on the right, each 128-bit half interleaves the low
two values of that half of `ymm2` and `ymm3`:

```
dword            7     6     5     4     3     2     1     0
ymm2            a7    a6    a5    a4    a3    a2    a1    a0
ymm3            b7    b6    b5    b4    b3    b2    b1    b0
            ------------------------------------------------
ymm1            b5    a5    b4    a4    b1    a1    b0    a0
```

The high half of the result takes dwords 4 and 5, and the low half dwords 0 and 1.

## Related

- [`unpcklps`](unpcklps.md) -- the legacy SSE form.
- [`vunpckhps`](vunpckhps.md) -- interleaves the high values.
- [`vunpcklpd`](vunpcklpd.md) -- interleaves double precision values.
- [`vpunpckldq`](vpunpckldq.md) -- interleaves the low-order doublewords as integers.
