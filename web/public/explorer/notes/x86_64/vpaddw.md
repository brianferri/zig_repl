# `vpaddw` -- **V**EX-Encoded **P**acked **Add** of **W**ord Integers

[PADDB/PADDW/PADDD/PADDQ -- Add Packed Integers](sdm/paddb.md)

## Opcodes

| Opcode                     | Instruction                            | CPUID                              | Description                                                                             |
| -------------------------- | -------------------------------------- | ---------------------------------- | --------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG FD /r`  | `VPADDW xmm1, xmm2, xmm3/m128`         | AVX                                | Add packed word integers from xmm2, xmm3/m128 and store in xmm1.                        |
| `VEX.256.66.0F.WIG FD /r`  | `VPADDW ymm1, ymm2, ymm3/m256`         | AVX2                               | Add packed word integers from ymm2, ymm3/m256 and store in ymm1.                        |
| `EVEX.128.66.0F.WIG FD /r` | `VPADDW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed word integers from xmm2, and xmm3/m128 and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.WIG FD /r` | `VPADDW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Add packed word integers from ymm2, and ymm3/m256 and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.WIG FD /r` | `VPADDW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Add packed word integers from zmm2, and zmm3/m512 and store in zmm1 using writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` comes from the rows' description: "Add packed word integers".

Each word wraps around on overflow: "the low 16 bits are written to the destination operand (that
is, the carry is ignored)".

For `vpaddw xmm1, xmm2, xmm3`, word 0 on the right, values read as unsigned:

```
xmm2       7 60000   200   100     1 32767 40000 65535
xmm3       0 10000   200   100     2     1 30000     1
      ------------------------------------------------
xmm1       7  4464   400   200     3 32768  4464     0
```

Words 0, 1 and 6 overflow and wrap: 65535 + 1 = 65536 leaves 0. Word 2 crosses from 32767 to
32768, which read as signed is the wrap from the largest value to -32768.

## Related

- [`paddw`](paddw.md) -- the legacy form.
- [`vpaddb`](vpaddb.md), [`vpaddd`](vpaddd.md), [`vpaddq`](vpaddq.md) -- add other element sizes.
- [`vpaddsw`](vpaddsw.md) -- adds signed words with signed saturation.
- [`vpaddusw`](vpaddusw.md) -- adds unsigned words with unsigned saturation.
- [`vpsubw`](vpsubw.md) -- subtracts.
