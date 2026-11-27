# `vpaddb` -- **V**EX-Encoded **P**acked **Add** of **B**yte Integers

[PADDB/PADDW/PADDD/PADDQ -- Add Packed Integers](sdm/paddb.md)

## Opcodes

| Opcode                     | Instruction                            | CPUID                              | Description                                                                             |
| -------------------------- | -------------------------------------- | ---------------------------------- | --------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG FC /r`  | `VPADDB xmm1, xmm2, xmm3/m128`         | AVX                                | Add packed byte integers from xmm2, and xmm3/m128 and store in xmm1.                    |
| `VEX.256.66.0F.WIG FC /r`  | `VPADDB ymm1, ymm2, ymm3/m256`         | AVX2                               | Add packed byte integers from ymm2, and ymm3/m256 and store in ymm1.                    |
| `EVEX.128.66.0F.WIG FC /r` | `VPADDB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed byte integers from xmm2, and xmm3/m128 and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.WIG FC /r` | `VPADDB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed byte integers from ymm2, and ymm3/m256 and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.WIG FC /r` | `VPADDB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Add packed byte integers from zmm2, and zmm3/m512 and store in zmm1 using writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` comes from the rows' description: "Add packed byte integers".

Each byte wraps around on overflow: "the low 8 bits are written to the destination operand (that
is, the carry is ignored)".

For `vpaddb xmm1, xmm2, xmm3`, byte 0 on the right, values read as unsigned:

```
xmm2     99    0  128  128   40   30   20   10    4    3    2    1  255  127  200  250
xmm3      1    0  127  128    5    5    5    5    1    1    1    1    1    1  100   10
      --------------------------------------------------------------------------------
xmm1    100    0  255    0   45   35   25   15    5    4    3    2    0  128   44    4
```

Bytes 0, 1, 3 and 12 overflow and wrap: 250 + 10 = 260 leaves 4. The sum lands in `xmm1`, and
`xmm2` and `xmm3` keep their values; [`vpaddusb`](vpaddusb.md) on the same bytes stops at 255.

## Related

- [`paddb`](paddb.md) -- the legacy form.
- [`vpaddw`](vpaddw.md), [`vpaddd`](vpaddd.md), [`vpaddq`](vpaddq.md) -- add wider elements.
- [`vpaddsb`](vpaddsb.md) -- adds signed bytes with signed saturation.
- [`vpaddusb`](vpaddusb.md) -- adds unsigned bytes with unsigned saturation.
- [`vpsubb`](vpsubb.md) -- subtracts.
