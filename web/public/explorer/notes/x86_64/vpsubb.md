# `vpsubb` -- **V**EX-Encoded **P**acked **Sub**tract of **B**yte Integers

[PSUBB/PSUBW/PSUBD -- Subtract Packed Integers](sdm/psubb.md)

## Opcodes

| Opcode                     | Instruction                            | CPUID                              | Description                                                                                |
| -------------------------- | -------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG F8 /r`  | `VPSUBB xmm1, xmm2, xmm3/m128`         | AVX                                | Subtract packed byte integers in xmm3/m128 from xmm2.                                      |
| `VEX.256.66.0F.WIG F8 /r`  | `VPSUBB ymm1, ymm2, ymm3/m256`         | AVX2                               | Subtract packed byte integers in ymm3/m256 from ymm2.                                      |
| `EVEX.128.66.0F.WIG F8 /r` | `VPSUBB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed byte integers in xmm3/m128 from xmm2 and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.WIG F8 /r` | `VPSUBB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed byte integers in ymm3/m256 from ymm2 and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.WIG F8 /r` | `VPSUBB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Subtract packed byte integers in zmm3/m512 from zmm2 and store in zmm1 using writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Subtract packed byte integers", give
the rest.

For `vpsubb xmm1, xmm2, xmm3`, byte 0 on the right, values read as unsigned, each byte of `xmm3`
subtracted from the byte of `xmm2`:

```
xmm2     99    0    1  200    8    7    6    5   40   30   20   10  128  255    0    3
xmm3      9    0    2  100    5    5    5    5    1    1    1   20    1  255    1    5
      --------------------------------------------------------------------------------
xmm1     90    0  255  100    3    2    1    0   39   29   19  246  127    0  255  254
```

A difference below 0 wraps: 3 - 5 = -2 leaves 254. Byte 3 is 128 - 1 = 127, which read as signed
is -128 - 1 wrapping to 127.

## Related

- [`psubb`](psubb.md) -- the legacy MMX and SSE2 form.
- [`vpsubw`](vpsubw.md), [`vpsubd`](vpsubd.md), [`vpsubq`](vpsubq.md) -- the word, doubleword
  and quadword forms.
- [`vpsubsb`](vpsubsb.md) -- subtracts with signed saturation.
- [`vpsubusb`](vpsubusb.md) -- subtracts with unsigned saturation.
- [`vpaddb`](vpaddb.md) -- adds.
