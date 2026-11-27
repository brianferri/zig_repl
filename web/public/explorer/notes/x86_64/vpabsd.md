# `vpabsd` -- **V**EX-Encoded **P**acked **Abs**olute Value of **D**oublewords

[PABSB/PABSW/PABSD/PABSQ -- Packed Absolute Value](sdm/pabsb.md)

## Opcodes

| Opcode                      | Instruction                              | CPUID                             | Description                                                                                                              |
| --------------------------- | ---------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F38.WIG 1E /r` | `VPABSD xmm1, xmm2/m128`                 | AVX                               | Compute the absolute value of 32- bit integers in xmm2/m128 and store UNSIGNED result in xmm1.                           |
| `VEX.256.66.0F38.WIG 1E /r` | `VPABSD ymm1, ymm2/m256`                 | AVX2                              | Compute the absolute value of 32-bit integers in ymm2/m256 and store UNSIGNED result in ymm1.                            |
| `EVEX.128.66.0F38.W0 1E /r` | `VPABSD xmm1 {k1}{z}, xmm2/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compute the absolute value of 32-bit integers in xmm2/m128/m32bcst and store UNSIGNED result in xmm1 using writemask k1. |
| `EVEX.256.66.0F38.W0 1E /r` | `VPABSD ymm1 {k1}{z}, ymm2/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compute the absolute value of 32-bit integers in ymm2/m256/m32bcst and store UNSIGNED result in ymm1 using writemask k1. |
| `EVEX.512.66.0F38.W0 1E /r` | `VPABSD zmm1 {k1}{z}, zmm2/m512/m32bcst` | AVX512F OR AVX10.1                | Compute the absolute value of 32-bit integers in zmm2/m512/m32bcst and store UNSIGNED result in zmm1 using writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `D` is the operand type code "d Doubleword, regardless of operand-size
attribute." (Volume 2D, section A.2.2, page A-2), and the rows work on 32-bit integers.

For `vpabsd xmm1, xmm2`, doubleword 0 on the right, `xmm2` read as signed and `xmm1` as
unsigned:

```
xmm2      -1000000     1000000          -1 -2147483648
      ------------------------------------------------
xmm1       1000000     1000000           1  2147483648
```

The VEX.128 form also clears the bits of `ymm1` above bit 127.

## Related

- [`pabsd`](pabsd.md) -- the legacy SSSE3 form.
- [`vpabsb`](vpabsb.md) -- works on bytes.
- [`vpabsw`](vpabsw.md) -- works on 16-bit words.
