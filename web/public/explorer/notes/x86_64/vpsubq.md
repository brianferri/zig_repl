# `vpsubq` -- **V**EX-Encoded **P**acked **Sub**tract of **Q**uadword Integers

[PSUBQ -- Subtract Packed Quadword Integers](sdm/psubq.md)

## Opcodes

| Opcode                    | Instruction                                    | CPUID                             | Description                                                                                            |
| ------------------------- | ---------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG FB/r`  | `VPSUBQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Subtract packed quadword integers in xmm3/m128 from xmm2.                                              |
| `VEX.256.66.0F.WIG FB /r` | `VPSUBQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Subtract packed quadword integers in ymm3/m256 from ymm2.                                              |
| `EVEX.128.66.0F.W1 FB /r` | `VPSUBQ xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Subtract packed quadword integers in xmm3/m128/m64bcst from xmm2 and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.W1 FB /r` | `VPSUBQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Subtract packed quadword integers in ymm3/m256/m64bcst from ymm2 and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.W1 FB/r`  | `VPSUBQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Subtract packed quadword integers in zmm3/m512/m64bcst from zmm2 and store in zmm1 using writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives the rest.

For the AVX2 form `vpsubq ymm1, ymm2, ymm3`, quadword 0 on the right, values read as unsigned:

```
ymm2                    100                    5  9223372036854775808                    0
ymm3                     23                    7                    1                    1
      ------------------------------------------------------------------------------------
ymm1                     77 18446744073709551614  9223372036854775807 18446744073709551615
```

Quadwords 0 and 2 go below 0 and wrap; quadword 1 is 2 to the power 63 less 1, the step from the
smallest signed quadword to the largest.

## Related

- [`psubq`](psubq.md) -- the legacy SSE2 form.
- [`vpsubb`](vpsubb.md), [`vpsubw`](vpsubw.md), [`vpsubd`](vpsubd.md) -- the byte, word and
  doubleword forms.
- [`vpaddq`](vpaddq.md) -- adds.
