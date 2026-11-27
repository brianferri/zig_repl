# `vpaddd` -- **V**EX-Encoded **P**acked **Add** of **D**oubleword Integers

[PADDB/PADDW/PADDD/PADDQ -- Add Packed Integers](sdm/paddb.md)

## Opcodes

| Opcode                    | Instruction                                    | CPUID                             | Description                                                                                           |
| ------------------------- | ---------------------------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG FE /r` | `VPADDD xmm1, xmm2, xmm3/m128`                 | AVX                               | Add packed doubleword integers from xmm2, xmm3/m128 and store in xmm1.                                |
| `VEX.256.66.0F.WIG FE /r` | `VPADDD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Add packed doubleword integers from ymm2, ymm3/m256 and store in ymm1.                                |
| `EVEX.128.66.0F.W0 FE /r` | `VPADDD xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Add packed doubleword integers from xmm2, and xmm3/m128/m32bcst and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.W0 FE /r` | `VPADDD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Add packed doubleword integers from ymm2, ymm3/m256/m32bcst and store in ymm1 using writemask k1.     |
| `EVEX.512.66.0F.W0 FE /r` | `VPADDD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Add packed doubleword integers from zmm2, zmm3/m512/m32bcst and store in zmm1 using writemask k1.     |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `D` comes from the rows' description: "Add packed doubleword integers".

Each doubleword wraps around on overflow: "the low 32 bits are written to the destination operand
(that is, the carry is ignored)".

For `vpaddd xmm1, xmm2, xmm3`, doubleword 0 on the right, values read as unsigned:

```
xmm2          100          7 3000000000 4294967295
xmm3           23          1 2000000000          2
      --------------------------------------------
xmm1          123          8  705032704          1
```

Doublewords 0 and 1 wrap: 3000000000 + 2000000000 = 5000000000, less 2 to the power 32 leaves
705032704.

## Related

- [`paddd`](paddd.md) -- the legacy form.
- [`vpaddb`](vpaddb.md), [`vpaddw`](vpaddw.md), [`vpaddq`](vpaddq.md) -- add other element sizes.
- [`vpsubd`](vpsubd.md) -- subtracts.
