# `vpsubusw` -- **V**EX-Encoded **P**acked **Sub**tract with **U**nsigned **S**aturation of **W**ord Integers

[PSUBUSB/PSUBUSW -- Subtract Packed Unsigned Integers With Unsigned Saturation](sdm/psubusb.md)

## Opcodes

| Opcode                     | Instruction                              | CPUID                              | Description                                                                                                                                               |
| -------------------------- | ---------------------------------------- | ---------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG D9 /r`  | `VPSUBUSW xmm1, xmm2, xmm3/m128`         | AVX                                | Subtract packed unsigned word integers in xmm3/m128 from packed unsigned word integers in xmm2 and saturate result.                                       |
| `VEX.256.66.0F.WIG D9 /r`  | `VPSUBUSW ymm1, ymm2, ymm3/m256`         | AVX2                               | Subtract packed unsigned word integers in ymm3/m256 from packed unsigned word integers in ymm2 and saturate result.                                       |
| `EVEX.128.66.0F.WIG D9 /r` | `VPSUBUSW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed unsigned word integers in xmm3/m128 from packed unsigned word integers in xmm2 and saturate results and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.WIG D9 /r` | `VPSUBUSW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Subtract packed unsigned word integers in ymm3/m256 from packed unsigned word integers in ymm2, saturate results and store in ymm1 using writemask k1.    |
| `EVEX.512.66.0F.WIG D9 /r` | `VPSUBUSW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Subtract packed unsigned word integers in zmm3/m512 from packed unsigned word integers in zmm2, saturate results and store in zmm1 using writemask k1.    |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Subtract packed unsigned word
integers", give the rest.

For `vpsubusw xmm1, xmm2, xmm3`, word 0 on the right, the same words as the
[`vpsubw`](vpsubw.md) figure:

```
xmm2       7 10000    20  1000 32768 65535     0     3
xmm3       0 60000     1  2000     1 65535     1     5
      ------------------------------------------------
xmm1       7     0    19     0 32767     0     0     0
```

Words 0, 1, 4 and 6 would go below 0 and stop at 0, where `vpsubw` wraps them.

## Related

- [`psubusw`](psubusw.md) -- the legacy MMX and SSE2 form.
- [`vpsubusb`](vpsubusb.md) -- the byte form.
- [`vpsubsw`](vpsubsw.md) -- the signed counterpart.
- [`vpsubw`](vpsubw.md) -- subtracts with wraparound.
- [`vpaddusw`](vpaddusw.md) -- adds with unsigned saturation.
