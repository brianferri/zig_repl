# `vpaddsw` -- **V**EX-Encoded **P**acked **Add** With **S**igned Saturation of **W**ord Integers

[PADDSB/PADDSW -- Add Packed Signed Integers with Signed Saturation](sdm/paddsb.md)

## Opcodes

| Opcode                     | Instruction                             | CPUID                              | Description                                                                                                          |
| -------------------------- | --------------------------------------- | ---------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG ED /r`  | `VPADDSW xmm1, xmm2, xmm3/m128`         | AVX                                | Add packed signed word integers from xmm3/m128 and xmm2 and saturate the results.                                    |
| `VEX.256.66.0F.WIG ED /r`  | `VPADDSW ymm1, ymm2, ymm3/m256`         | AVX2                               | Add packed signed word integers from ymm2, and ymm3/m256 and store the saturated results in ymm1.                    |
| `EVEX.128.66.0F.WIG ED /r` | `VPADDSW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed signed word integers from xmm2, and xmm3/m128 and store the saturated results in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG ED /r` | `VPADDSW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed signed word integers from ymm2, and ymm3/m256 and store the saturated results in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG ED /r` | `VPADDSW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Add packed signed word integers from zmm2, and zmm3/m512 and store the saturated results in zmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` comes from the rows' description: "Add packed signed word integers".

A sum outside the signed word range clamps: "When an individual word result is beyond the range of
a signed word integer (that is, greater than 7FFFH or less than 8000H), the saturated value of
7FFFH or 8000H, respectively, is written to the destination operand."

For `vpaddsw xmm1, xmm2, xmm3`, word 0 on the right, values read as signed:

```
xmm2        7 -20000    200    100     -1  32767 -30000  30000
xmm3        0 -20000    200    100      1      1 -10000  10000
      --------------------------------------------------------
xmm1        7 -32768    400    200      0  32767 -32768  32767
```

Words 0, 1, 2 and 6 leave the signed range and clamp to 32767 or -32768.

## Related

- [`paddsw`](paddsw.md) -- the legacy form.
- [`vpaddsb`](vpaddsb.md) -- adds signed bytes.
- [`vpaddusw`](vpaddusw.md) -- the unsigned counterpart.
- [`vpaddw`](vpaddw.md) -- adds words with wraparound.
- [`vpsubsw`](vpsubsw.md) -- subtracts with signed saturation.
