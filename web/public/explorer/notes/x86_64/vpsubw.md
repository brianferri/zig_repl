# `vpsubw` -- **V**EX-Encoded **P**acked **Sub**tract of **W**ord Integers

[PSUBB/PSUBW/PSUBD -- Subtract Packed Integers](sdm/psubb.md)

## Opcodes

| Opcode                     | Instruction                            | CPUID                              | Description                                                                                |
| -------------------------- | -------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG F9 /r`  | `VPSUBW xmm1, xmm2, xmm3/m128`         | AVX                                | Subtract packed word integers in xmm3/m128 from xmm2.                                      |
| `VEX.256.66.0F.WIG F9 /r`  | `VPSUBW ymm1, ymm2, ymm3/m256`         | AVX2                               | Subtract packed word integers in ymm3/m256 from ymm2.                                      |
| `EVEX.128.66.0F.WIG F9 /r` | `VPSUBW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed word integers in xmm3/m128 from xmm2 and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.WIG F9 /r` | `VPSUBW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed word integers in ymm3/m256 from ymm2 and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.WIG F9 /r` | `VPSUBW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Subtract packed word integers in zmm3/m512 from zmm2 and store in zmm1 using writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Subtract packed word integers", give
the rest.

For `vpsubw xmm1, xmm2, xmm3`, word 0 on the right, values read as unsigned, each word of `xmm3`
subtracted from the word of `xmm2`:

```
xmm2       7 10000    20  1000 32768 65535     0     3
xmm3       0 60000     1  2000     1 65535     1     5
      ------------------------------------------------
xmm1       7 15536    19 64536 32767     0 65535 65534
```

Words 0, 1, 4 and 6 go below 0 and wrap: 3 - 5 = -2 leaves 65534.

## Related

- [`psubw`](psubw.md) -- the legacy MMX and SSE2 form.
- [`vpsubb`](vpsubb.md), [`vpsubd`](vpsubd.md), [`vpsubq`](vpsubq.md) -- the byte, doubleword
  and quadword forms.
- [`vpsubsw`](vpsubsw.md) -- subtracts with signed saturation.
- [`vpsubusw`](vpsubusw.md) -- subtracts with unsigned saturation.
- [`vpaddw`](vpaddw.md) -- adds.
