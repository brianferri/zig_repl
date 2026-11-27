# `vpabsb` -- **V**EX-Encoded **P**acked **Abs**olute Value of **B**ytes

[PABSB/PABSW/PABSD/PABSQ -- Packed Absolute Value](sdm/pabsb.md)

## Opcodes

| Opcode                       | Instruction                      | CPUID                              | Description                                                                                            |
| ---------------------------- | -------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F38.WIG 1C /r`  | `VPABSB xmm1, xmm2/m128`         | AVX                                | Compute the absolute value of bytes in xmm2/m128 and store UNSIGNED result in xmm1.                    |
| `VEX.256.66.0F38.WIG 1C /r`  | `VPABSB ymm1, ymm2/m256`         | AVX2                               | Compute the absolute value of bytes in ymm2/m256 and store UNSIGNED result in ymm1.                    |
| `EVEX.128.66.0F38.WIG 1C /r` | `VPABSB xmm1 {k1}{z}, xmm2/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compute the absolute value of bytes in xmm2/m128 and store UNSIGNED result in xmm1 using writemask k1. |
| `EVEX.256.66.0F38.WIG 1C /r` | `VPABSB ymm1 {k1}{z}, ymm2/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compute the absolute value of bytes in ymm2/m256 and store UNSIGNED result in ymm1 using writemask k1. |
| `EVEX.512.66.0F38.WIG 1C /r` | `VPABSB zmm1 {k1}{z}, zmm2/m512` | AVX512BW OR AVX10.1                | Compute the absolute value of bytes in zmm2/m512 and store UNSIGNED result in zmm1 using writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` is the element the entry's Description names: "PABSB operates on signed
bytes".

For `vpabsb xmm1, xmm2`, byte 0 on the right, `xmm2` read as signed bytes and `xmm1` as
unsigned:

```
xmm2     -9    9  -64   64   -4    3   -2    1 -100  100   -5    5  127    0   -1 -128
      --------------------------------------------------------------------------------
xmm1      9    9   64   64    4    3    2    1  100  100    5    5  127    0    1  128
```

Byte 0 is -128, whose absolute value 128 only fits because the result is unsigned.

## Related

- [`pabsb`](pabsb.md) -- the legacy SSSE3 form.
- [`vpabsw`](vpabsw.md) -- works on 16-bit words.
- [`vpabsd`](vpabsd.md) -- works on 32-bit integers.
