# `vpaddq` -- **V**EX-Encoded **P**acked **Add** of **Q**uadword Integers

[PADDB/PADDW/PADDD/PADDQ -- Add Packed Integers](sdm/paddb.md)

## Opcodes

| Opcode                    | Instruction                                    | CPUID                             | Description                                                                                         |
| ------------------------- | ---------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG D4 /r` | `VPADDQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Add packed quadword integers from xmm2, xmm3/m128 and store in xmm1.                                |
| `VEX.256.66.0F.WIG D4 /r` | `VPADDQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Add packed quadword integers from ymm2, ymm3/m256 and store in ymm1.                                |
| `EVEX.128.66.0F.W1 D4 /r` | `VPADDQ xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Add packed quadword integers from xmm2, and xmm3/m128/m64bcst and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.W1 D4 /r` | `VPADDQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Add packed quadword integers from ymm2, ymm3/m256/m64bcst and store in ymm1 using writemask k1.     |
| `EVEX.512.66.0F.W1 D4 /r` | `VPADDQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Add packed quadword integers from zmm2, zmm3/m512/m64bcst and store in zmm1 using writemask k1.     |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `Q` comes from the rows' description: "Add packed quadword integers".

Each quadword wraps around on overflow: "the low 64 bits are written to the destination operand
(that is, the carry is ignored)".

For the AVX2 form `vpaddq ymm1, ymm2, ymm3`, quadword 0 on the right, values read as unsigned:

```
ymm2                    100                    5  9223372036854775808 18446744073709551615
ymm3                     23                    7  9223372036854775808                    1
      ------------------------------------------------------------------------------------
ymm1                    123                   12                    0                    0
```

Quadwords 0 and 1 wrap to 0: each sum is exactly 2 to the power 64, and the carry out of bit 63
is dropped.

## Related

- [`paddq`](paddq.md) -- the legacy form.
- [`vpaddb`](vpaddb.md), [`vpaddw`](vpaddw.md), [`vpaddd`](vpaddd.md) -- add narrower elements.
- [`vpsubq`](vpsubq.md) -- subtracts.
