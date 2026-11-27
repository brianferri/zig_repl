# `vpaddusw` -- **V**EX-Encoded **P**acked **Add** With **U**nsigned **S**aturation of **W**ord Integers

[PADDUSB/PADDUSW -- Add Packed Unsigned Integers With Unsigned Saturation](sdm/paddusb.md)

## Opcodes

| Opcode                     | Instruction                              | CPUID                              | Description                                                                                                            |
| -------------------------- | ---------------------------------------- | ---------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG DD /r`  | `VPADDUSW xmm1, xmm2, xmm3/m128`         | AVX                                | Add packed unsigned word integers from xmm3/m128 to xmm2 and saturate the results.                                     |
| `VEX.256.66.0F.WIG DD /r`  | `VPADDUSW ymm1, ymm2, ymm3/m256`         | AVX2                               | Add packed unsigned word integers from ymm2, and ymm3/m256 and store the saturated results in ymm1.                    |
| `EVEX.128.66.0F.WIG DD /r` | `VPADDUSW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed unsigned word integers from xmm2, and xmm3/m128 and store the saturated results in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG DD /r` | `VPADDUSW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed unsigned word integers from ymm2, and ymm3/m256 and store the saturated results in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG DD /r` | `VPADDUSW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Add packed unsigned word integers from zmm2, and zmm3/m512 and store the saturated results in zmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` comes from the rows' description: "Add packed unsigned word integers".

A sum above the word range clamps: "When an individual word result is beyond the range of an
unsigned word integer (that is, greater than FFFFH), the saturated value of FFFFH is written to
the destination operand."

For `vpaddusw xmm1, xmm2, xmm3`, word 0 on the right, the same words as the
[`vpaddw`](vpaddw.md) figure:

```
xmm2       7 60000   200   100     1 32767 40000 65535
xmm3       0 10000   200   100     2     1 30000     1
      ------------------------------------------------
xmm1       7 65535   400   200     3 32768 65535 65535
```

Words 0, 1 and 6 pass 65535 and stop there; word 2 reaches 32768, which is in range for an
unsigned word.

## Related

- [`paddusw`](paddusw.md) -- the legacy form.
- [`vpaddusb`](vpaddusb.md) -- adds unsigned bytes.
- [`vpaddsw`](vpaddsw.md) -- the signed counterpart.
- [`vpaddw`](vpaddw.md) -- adds words with wraparound.
- [`vpsubusw`](vpsubusw.md) -- subtracts with unsigned saturation.
