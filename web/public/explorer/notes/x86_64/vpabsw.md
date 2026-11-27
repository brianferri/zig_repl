# `vpabsw` -- **V**EX-Encoded **P**acked **Abs**olute Value of **W**ords

[PABSB/PABSW/PABSD/PABSQ -- Packed Absolute Value](sdm/pabsb.md)

## Opcodes

| Opcode                       | Instruction                      | CPUID                              | Description                                                                                                      |
| ---------------------------- | -------------------------------- | ---------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 1D /r`  | `VPABSW xmm1, xmm2/m128`         | AVX                                | Compute the absolute value of 16- bit integers in xmm2/m128 and store UNSIGNED result in xmm1.                   |
| `VEX.256.66.0F38.WIG 1D /r`  | `VPABSW ymm1, ymm2/m256`         | AVX2                               | Compute the absolute value of 16-bit integers in ymm2/m256 and store UNSIGNED result in ymm1.                    |
| `EVEX.128.66.0F38.WIG 1D /r` | `VPABSW xmm1 {k1}{z}, xmm2/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compute the absolute value of 16-bit integers in xmm2/m128 and store UNSIGNED result in xmm1 using writemask k1. |
| `EVEX.256.66.0F38.WIG 1D /r` | `VPABSW ymm1 {k1}{z}, ymm2/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compute the absolute value of 16-bit integers in ymm2/m256 and store UNSIGNED result in ymm1 using writemask k1. |
| `EVEX.512.66.0F38.WIG 1D /r` | `VPABSW zmm1 {k1}{z}, zmm2/m512` | AVX512BW OR AVX10.1                | Compute the absolute value of 16-bit integers in zmm2/m512 and store UNSIGNED result in zmm1 using writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` is the element the entry's Description names: "PABSW operates on signed
16-bit words".

For `vpabsw xmm1, xmm2`, word 0 on the right, `xmm2` read as signed words and `xmm1` as
unsigned:

```
xmm2       -7      7   -300    300  32767      0     -1 -32768
      --------------------------------------------------------
xmm1        7      7    300    300  32767      0      1  32768
```

Word 0 is -32768, and its absolute value 32768 fits the unsigned result.

## Related

- [`pabsw`](pabsw.md) -- the legacy SSSE3 form.
- [`vpabsb`](vpabsb.md) -- works on bytes.
- [`vpabsd`](vpabsd.md) -- works on 32-bit integers.
