# `vpaddusb` -- **V**EX-Encoded **P**acked **Add** With **U**nsigned **S**aturation of **B**yte Integers

[PADDUSB/PADDUSW -- Add Packed Unsigned Integers With Unsigned Saturation](sdm/paddusb.md)

## Opcodes

| Opcode                     | Instruction                              | CPUID                              | Description                                                                                                            |
| -------------------------- | ---------------------------------------- | ---------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.660F.WIG DC /r`   | `VPADDUSB xmm1, xmm2, xmm3/m128`         | AVX                                | Add packed unsigned byte integers from xmm3/m128 to xmm2 and saturate the results.                                     |
| `VEX.256.66.0F.WIG DC /r`  | `VPADDUSB ymm1, ymm2, ymm3/m256`         | AVX2                               | Add packed unsigned byte integers from ymm2, and ymm3/m256 and store the saturated results in ymm1.                    |
| `EVEX.128.66.0F.WIG DC /r` | `VPADDUSB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed unsigned byte integers from xmm2, and xmm3/m128 and store the saturated results in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG DC /r` | `VPADDUSB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed unsigned byte integers from ymm2, and ymm3/m256 and store the saturated results in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG DC /r` | `VPADDUSB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Add packed unsigned byte integers from zmm2, and zmm3/m512 and store the saturated results in zmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` comes from the rows' description: "Add packed unsigned byte integers".

A sum above the byte range clamps: "When an individual byte result is beyond the range of an
unsigned byte integer (that is, greater than FFH), the saturated value of FFH is written to the
destination operand."

For `vpaddusb xmm1, xmm2, xmm3`, byte 0 on the right, the same bytes as the
[`vpaddb`](vpaddb.md) figure, read as unsigned:

```
xmm2     99    0  128  128   40   30   20   10    4    3    2    1  255  127  200  250
xmm3      1    0  127  128    5    5    5    5    1    1    1    1    1    1  100   10
      --------------------------------------------------------------------------------
xmm1    100    0  255  255   45   35   25   15    5    4    3    2  255  128  255  255
```

Bytes 0, 1, 3 and 12 pass 255 and stop there, where `vpaddb` wraps them to 4, 44, 0 and 0.

## Related

- [`paddusb`](paddusb.md) -- the legacy form.
- [`vpaddusw`](vpaddusw.md) -- adds unsigned words.
- [`vpaddsb`](vpaddsb.md) -- the signed counterpart.
- [`vpaddb`](vpaddb.md) -- adds bytes with wraparound.
- [`vpsubusb`](vpsubusb.md) -- subtracts with unsigned saturation.
