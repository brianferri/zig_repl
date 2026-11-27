# `vpsadbw` -- **V**EX-Encoded **P**acked **S**um of **A**bsolute **D**ifferences of **B**ytes into **W**ords

[PSADBW -- Compute Sum of Absolute Differences](sdm/psadbw.md)

## Opcodes

| Opcode                     | Instruction                     | CPUID                              | Description                                                                                                                                                                                                            |
| -------------------------- | ------------------------------- | ---------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG F6 /r`  | `VPSADBW xmm1, xmm2, xmm3/m128` | AVX                                | Computes the absolute differences of the packed unsigned byte integers from xmm3 /m128 and xmm2; the 8 low differences and 8 high differences are then summed separately to produce two unsigned word integer results. |
| `VEX.256.66.0F.WIG F6 /r`  | `VPSADBW ymm1, ymm2, ymm3/m256` | AVX2                               | Computes the absolute differences of the packed unsigned byte integers from ymm3 /m256 and ymm2; then each consecutive 8 differences are summed separately to produce four unsigned word integer results.              |
| `EVEX.128.66.0F.WIG F6 /r` | `VPSADBW xmm1, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Computes the absolute differences of the packed unsigned byte integers from xmm3 /m128 and xmm2; then each consecutive 8 differences are summed separately to produce two unsigned word integer results.               |
| `EVEX.256.66.0F.WIG F6 /r` | `VPSADBW ymm1, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Computes the absolute differences of the packed unsigned byte integers from ymm3 /m256 and ymm2; then each consecutive 8 differences are summed separately to produce four unsigned word integer results.              |
| `EVEX.512.66.0F.WIG F6 /r` | `VPSADBW zmm1, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Computes the absolute differences of the packed unsigned byte integers from zmm3 /m512 and zmm2; then each consecutive 8 differences are summed separately to produce eight unsigned word integer results.             |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "the packed unsigned byte integers
... unsigned word integer results", give the rest.

For `vpsadbw xmm1, xmm2, xmm3`, byte 0 on the right, values read as unsigned; the result row is
drawn in words, each under the two bytes it occupies:

```
xmm2      8    7    6    5    4    3    2    1    5    5  255    0   40   30   20   10
xmm3      1    2    3    4    5    6    7    8    9    1    0  255   50   30   18   12
      --------------------------------------------------------------------------------
xmm1           0         0         0        32         0         0         0       532
```

The absolute differences of bytes 0 to 7 are 2, 2, 0, 10, 255, 255, 4 and 4, which sum to 532 in
word 0; bytes 8 to 15 sum to 32 in word 4. The other words are cleared.

## Related

- [`psadbw`](psadbw.md) -- the legacy SSE and SSE2 form.
- [`vpsubusb`](vpsubusb.md) -- subtracts unsigned bytes with saturation.
