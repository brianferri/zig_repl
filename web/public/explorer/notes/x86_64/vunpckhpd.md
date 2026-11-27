# `vunpckhpd` -- **V**EX-Encoded **Unp**a**ck** and Interleave **H**igh **P**acked **D**ouble Precision Floating-Point Values

[UNPCKHPD -- Unpack and Interleave High Packed Double Precision Floating-Point
Values](sdm/unpckhpd.md)

## Opcodes

| Opcode                    | Instruction                                       | CPUID                             | Description                                                                                                                               |
| ------------------------- | ------------------------------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 15 /r` | `VUNPCKHPD xmm1,xmm2, xmm3/m128`                  | AVX                               | Unpacks and Interleaves double precision floating-point values from high quadwords of xmm2 and xmm3/m128.                                 |
| `VEX.256.66.0F.WIG 15 /r` | `VUNPCKHPD ymm1,ymm2, ymm3/m256`                  | AVX                               | Unpacks and Interleaves double precision floating-point values from high quadwords of ymm2 and ymm3/m256.                                 |
| `EVEX.128.66.0F.W1 15 /r` | `VUNPCKHPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Unpacks and Interleaves double precision floating-point values from high quadwords of xmm2 and xmm3/m128/m64bcst subject to writemask k1. |
| `EVEX.256.66.0F.W1 15 /r` | `VUNPCKHPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Unpacks and Interleaves double precision floating-point values from high quadwords of ymm2 and ymm3/m256/m64bcst subject to writemask k1. |
| `EVEX.512.66.0F.W1 15 /r` | `VUNPCKHPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Unpacks and Interleaves double precision floating-point values from high quadwords of zmm2 and zmm3/m512/m64bcst subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vunpckhpd ymm1, ymm2, ymm3`, quadword 0 on the right, each 128-bit half takes the high value
of that half of `ymm2`, then of `ymm3`:

```
qword            3     2     1     0
ymm2            a3    a2    a1    a0
ymm3            b3    b2    b1    b0
            ------------------------
ymm1            b3    a3    b1    a1
```

## Related

- [`unpckhpd`](unpckhpd.md) -- the legacy SSE2 form.
- [`vunpcklpd`](vunpcklpd.md) -- interleaves the low values.
- [`vunpckhps`](vunpckhps.md) -- interleaves single precision values.
- [`vpunpckhqdq`](vpunpckhqdq.md) -- interleaves the high-order quadwords as integers.
