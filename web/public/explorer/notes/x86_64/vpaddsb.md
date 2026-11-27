# `vpaddsb` -- **V**EX-Encoded **P**acked **Add** With **S**igned Saturation of **B**yte Integers

[PADDSB/PADDSW -- Add Packed Signed Integers with Signed Saturation](sdm/paddsb.md)

## Opcodes

| Opcode                     | Instruction                             | CPUID                              | Description                                                                                                          |
| -------------------------- | --------------------------------------- | ---------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG EC /r`  | `VPADDSB xmm1, xmm2, xmm3/m128`         | AVX                                | Add packed signed byte integers from xmm3/m128 and xmm2 saturate the results.                                        |
| `VEX.256.66.0F.WIG EC /r`  | `VPADDSB ymm1, ymm2, ymm3/m256`         | AVX2                               | Add packed signed byte integers from ymm2, and ymm3/m256 and store the saturated results in ymm1.                    |
| `EVEX.128.66.0F.WIG EC /r` | `VPADDSB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed signed byte integers from xmm2, and xmm3/m128 and store the saturated results in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG EC /r` | `VPADDSB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed signed byte integers from ymm2, and ymm3/m256 and store the saturated results in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG EC /r` | `VPADDSB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Add packed signed byte integers from zmm2, and zmm3/m512 and store the saturated results in zmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` comes from the rows' description: "Add packed signed byte integers".

A sum outside the signed byte range clamps: "When an individual byte result is beyond the range of
a signed byte integer (that is, greater than 7FH or less than 80H), the saturated value of 7FH or
80H, respectively, is written to the destination operand."

For `vpaddsb xmm1, xmm2, xmm3`, byte 0 on the right, values read as signed:

```
xmm2     99    0   64 -128   40   30  -20  -10    4    3    2    1   -1  127 -100  100
xmm3     -1    0   64   -1    5    5    5    5    1    1    1    1    1    1 -100  100
      --------------------------------------------------------------------------------
xmm1     98    0  127 -128   45   35  -15   -5    5    4    3    2    0  127 -128  127
```

Byte 0 is 100 + 100 = 200 and clamps to 127; byte 1 is -200 and clamps to -128.
[`vpaddb`](vpaddb.md) would wrap them to -56 and 56.

## Related

- [`paddsb`](paddsb.md) -- the legacy form.
- [`vpaddsw`](vpaddsw.md) -- adds signed words.
- [`vpaddusb`](vpaddusb.md) -- the unsigned counterpart.
- [`vpaddb`](vpaddb.md) -- adds bytes with wraparound.
- [`vpsubsb`](vpsubsb.md) -- subtracts with signed saturation.
