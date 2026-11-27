# `vshufps` -- **V**EX-Encoded Interleave **Shuf**fle, **P**acked Quadruplets of **S**ingle Precision Floating-Point Values

[SHUFPS -- Packed Interleave Shuffle of Quadruplets of Single Precision
Floating-Point Values](sdm/shufps.md)

## Opcodes

| Opcode                    | Instruction                                          | CPUID                             | Description                                                                                                                                                              |
| ------------------------- | ---------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.0F.WIG C6 /r ib` | `VSHUFPS xmm1, xmm2, xmm3/m128, imm8`                | AVX                               | Select from quadruplet of single precision floating-point values in xmm1 and xmm2/m128 using imm8, interleaved result pairs are stored in xmm1.                          |
| `VEX.256.0F.WIG C6 /r ib` | `VSHUFPS ymm1, ymm2, ymm3/m256, imm8`                | AVX                               | Select from quadruplet of single precision floating-point values in ymm2 and ymm3/m256 using imm8, interleaved result pairs are stored in ymm1.                          |
| `EVEX.128.0F.W0 C6 /r ib` | `VSHUFPS xmm1{k1}{z}, xmm2, xmm3/m128/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Select from quadruplet of single precision floating-point values in xmm1 and xmm2/m128 using imm8, interleaved result pairs are stored in xmm1, subject to writemask k1. |
| `EVEX.256.0F.W0 C6 /r ib` | `VSHUFPS ymm1{k1}{z}, ymm2, ymm3/m256/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Select from quadruplet of single precision floating-point values in ymm2 and ymm3/m256 using imm8, interleaved result pairs are stored in ymm1, subject to writemask k1. |
| `EVEX.512.0F.W0 C6 /r ib` | `VSHUFPS zmm1{k1}{z}, zmm2, zmm3/m512/m32bcst, imm8` | AVX512F OR AVX10.1                | Select from quadruplet of single precision floating-point values in zmm2 and zmm3/m512 using imm8, interleaved result pairs are stored in zmm1, subject to writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives the rest.

For `vshufps ymm1, ymm2, ymm3, 0x9c`, dword 0 on the right, each 128-bit half shuffles on its
own with the same four fields of imm8 (binary 10 01 11 00): the low two results of a half come
from that half of `ymm2`, the high two from that half of `ymm3`:

```
dword            7     6     5     4     3     2     1     0
ymm2            a7    a6    a5    a4    a3    a2    a1    a0
ymm3            b7    b6    b5    b4    b3    b2    b1    b0
imm8            10    01    11    00    10    01    11    00
            ------------------------------------------------
ymm1            b6    b5    a7    a4    b2    b1    a3    a0
```

Field 11 under dword 5 picks a7, dword 3 of the high half; every element stays in its half.

## Related

- [`shufps`](shufps.md) -- the legacy SSE form.
- [`vshufpd`](vshufpd.md) -- shuffles double precision values.
- [`vpshufd`](vpshufd.md) -- shuffles doublewords from one source.
- [`vunpckhps`](vunpckhps.md), [`vunpcklps`](vunpcklps.md) -- interleave the high or low
  single precision values.
