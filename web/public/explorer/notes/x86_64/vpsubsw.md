# `vpsubsw` -- **V**EX-Encoded **P**acked **Sub**tract with **S**igned Saturation of **W**ord Integers

[PSUBSB/PSUBSW -- Subtract Packed Signed Integers With Signed Saturation](sdm/psubsb.md)

## Opcodes

| Opcode                     | Instruction                             | CPUID                              | Description                                                                                                                                           |
| -------------------------- | --------------------------------------- | ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG E9 /r`  | `VPSUBSW xmm1, xmm2, xmm3/m128`         | AVX                                | Subtract packed signed word integers in xmm3/m128 from packed signed word integers in xmm2 and saturate results.                                      |
| `VEX.256.66.0F.WIG E9 /r`  | `VPSUBSW ymm1, ymm2, ymm3/m256`         | AVX2                               | Subtract packed signed word integers in ymm3/m256 from packed signed word integers in ymm2 and saturate results.                                      |
| `EVEX.128.66.0F.WIG E9 /r` | `VPSUBSW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed signed word integers in xmm3/m128 from packed signed word integers in xmm2 and saturate results and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.WIG E9 /r` | `VPSUBSW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed signed word integers in ymm3/m256 from packed signed word integers in ymm2 and saturate results and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.WIG E9 /r` | `VPSUBSW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Subtract packed signed word integers in zmm3/m512 from packed signed word integers in zmm2 and saturate results and store in zmm1 using writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Subtract packed signed word
integers", give the rest.

For `vpsubsw xmm1, xmm2, xmm3`, word 0 on the right, values read as signed, each word of `xmm3`
subtracted from the word of `xmm2`:

```
xmm2        7 -20000     20   1000  32767 -32768  30000 -30000
xmm3        0  20000      1   2000     -1      1 -10000  10000
      --------------------------------------------------------
xmm1        7 -32768     19  -1000  32767 -32768  32767 -32768
```

Words 0, 1, 2, 3 and 6 leave the signed range and clamp to 32767 or -32768.

## Related

- [`psubsw`](psubsw.md) -- the legacy MMX and SSE2 form.
- [`vpsubsb`](vpsubsb.md) -- the byte form.
- [`vpsubusw`](vpsubusw.md) -- the unsigned counterpart.
- [`vpsubw`](vpsubw.md) -- subtracts with wraparound.
- [`vpaddsw`](vpaddsw.md) -- adds with signed saturation.
