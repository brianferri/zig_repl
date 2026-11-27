# `vpsubusb` -- **V**EX-Encoded **P**acked **Sub**tract with **U**nsigned **S**aturation of **B**yte Integers

[PSUBUSB/PSUBUSW -- Subtract Packed Unsigned Integers With Unsigned Saturation](sdm/psubusb.md)

## Opcodes

| Opcode                     | Instruction                              | CPUID                              | Description                                                                                                                                            |
| -------------------------- | ---------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG D8 /r`  | `VPSUBUSB xmm1, xmm2, xmm3/m128`         | AVX                                | Subtract packed unsigned byte integers in xmm3/m128 from packed unsigned byte integers in xmm2 and saturate result.                                    |
| `VEX.256.66.0F.WIG D8 /r`  | `VPSUBUSB ymm1, ymm2, ymm3/m256`         | AVX2                               | Subtract packed unsigned byte integers in ymm3/m256 from packed unsigned byte integers in ymm2 and saturate result.                                    |
| `EVEX.128.66.0F.WIG D8 /r` | `VPSUBUSB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed unsigned byte integers in xmm3/m128 from packed unsigned byte integers in xmm2, saturate results and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.WIG D8 /r` | `VPSUBUSB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed unsigned byte integers in ymm3/m256 from packed unsigned byte integers in ymm2, saturate results and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.WIG D8 /r` | `VPSUBUSB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Subtract packed unsigned byte integers in zmm3/m512 from packed unsigned byte integers in zmm2, saturate results and store in zmm1 using writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Subtract packed unsigned byte
integers", give the rest.

For `vpsubusb xmm1, xmm2, xmm3`, byte 0 on the right, the same bytes as the
[`vpsubb`](vpsubb.md) figure, read as unsigned:

```
xmm2     99    0    1  200    8    7    6    5   40   30   20   10  128  255    0    3
xmm3      9    0    2  100    5    5    5    5    1    1    1   20    1  255    1    5
      --------------------------------------------------------------------------------
xmm1     90    0    0  100    3    2    1    0   39   29   19    0  127    0    0    0
```

Bytes 0, 1, 4 and 13 would go below 0 and stop at 0, where `vpsubb` wraps them to 254, 255, 246
and 255.

## Related

- [`psubusb`](psubusb.md) -- the legacy MMX and SSE2 form.
- [`vpsubusw`](vpsubusw.md) -- the word form.
- [`vpsubsb`](vpsubsb.md) -- the signed counterpart.
- [`vpsubb`](vpsubb.md) -- subtracts with wraparound.
- [`vpaddusb`](vpaddusb.md) -- adds with unsigned saturation.
