# `vpsubsb` -- **V**EX-Encoded **P**acked **Sub**tract with **S**igned Saturation of **B**yte Integers

[PSUBSB/PSUBSW -- Subtract Packed Signed Integers With Signed Saturation](sdm/psubsb.md)

## Opcodes

| Opcode                     | Instruction                             | CPUID                              | Description                                                                                                                                           |
| -------------------------- | --------------------------------------- | ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG E8 /r`  | `VPSUBSB xmm1, xmm2, xmm3/m128`         | AVX                                | Subtract packed signed byte integers in xmm3/m128 from packed signed byte integers in xmm2 and saturate results.                                      |
| `VEX.256.66.0F.WIG E8 /r`  | `VPSUBSB ymm1, ymm2, ymm3/m256`         | AVX2                               | Subtract packed signed byte integers in ymm3/m256 from packed signed byte integers in ymm2 and saturate results.                                      |
| `EVEX.128.66.0F.WIG E8 /r` | `VPSUBSB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed signed byte integers in xmm3/m128 from packed signed byte integers in xmm2 and saturate results and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.WIG E8 /r` | `VPSUBSB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed signed byte integers in ymm3/m256 from packed signed byte integers in ymm2 and saturate results and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.WIG E8 /r` | `VPSUBSB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Subtract packed signed byte integers in zmm3/m512 from packed signed byte integers in zmm2 and saturate results and store in zmm1 using writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Subtract packed signed byte
integers", give the rest.

For `vpsubsb xmm1, xmm2, xmm3`, byte 0 on the right, values read as signed, each byte of `xmm3`
subtracted from the byte of `xmm2`:

```
xmm2     99    0    1    0    8    7    6   -5   40   30   20   10  127 -128  100 -100
xmm3      9    0    2 -128    5    5    5    5    1    1    1   20   -1    1 -100  100
      --------------------------------------------------------------------------------
xmm1     90    0   -1  127    3    2    1  -10   39   29   19  -10  127 -128  127 -128
```

Byte 0 is -100 - 100 = -200 and clamps to -128; byte 12 is 0 - (-128) = 128 and clamps to 127.

## Related

- [`psubsb`](psubsb.md) -- the legacy MMX and SSE2 form.
- [`vpsubsw`](vpsubsw.md) -- the word form.
- [`vpsubusb`](vpsubusb.md) -- the unsigned counterpart.
- [`vpsubb`](vpsubb.md) -- subtracts with wraparound.
- [`vpaddsb`](vpaddsb.md) -- adds with signed saturation.
