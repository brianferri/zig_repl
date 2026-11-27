# `vpcmpeqq` -- **V**EX-Encoded **P**acked **C**o**mp**are for **Eq**ual of **Q**word Data

[PCMPEQQ -- Compare Packed Qword Data for Equal](sdm/pcmpeqq.md)

## Opcodes

| Opcode                      | Instruction                                 | CPUID                             | Description                                                                                                                                                                           |
| --------------------------- | ------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 29 /r` | `VPCMPEQQ xmm1, xmm2, xmm3/m128`            | AVX                               | Compare packed quadwords in xmm3/m128 and xmm2 for equality.                                                                                                                          |
| `VEX.256.66.0F38.WIG 29 /r` | `VPCMPEQQ ymm1, ymm2, ymm3 /m256`           | AVX2                              | Compare packed quadwords in ymm3/m256 and ymm2 for equality.                                                                                                                          |
| `EVEX.128.66.0F38.W1 29 /r` | `VPCMPEQQ k1 {k2}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare Equal between int64 vector xmm2 and int64 vector xmm3/m128/m64bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.256.66.0F38.W1 29 /r` | `VPCMPEQQ k1 {k2}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare Equal between int64 vector ymm2 and int64 vector ymm3/m256/m64bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.512.66.0F38.W1 29 /r` | `VPCMPEQQ k1 {k2}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Compare Equal between int64 vector zmm2 and int64 vector zmm3/m512/m64bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |

The entry title names the instruction ("Compare Packed Qword Data for Equal", reordered here to
follow the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present
all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For the AVX2 form `vpcmpeqq ymm1, ymm2, ymm3`, quadword 0 on the right, in hex:

```
ymm2   123456789abcdef0 ffffffffffffffff 0000000000000001 8000000000000000
ymm3   123456789abcdef0 0000000000000000 8000000000000000 0000000000000001
      --------------------------------------------------------------------
ymm1   ffffffffffffffff 0000000000000000 0000000000000000 0000000000000000
```

Only quadword 3 matches in all 64 bits, so it is the only one set to all ones.

## Related

- [`pcmpeqq`](pcmpeqq.md) -- the legacy SSE4.1 form.
- [`vpcmpeqb`](vpcmpeqb.md), [`vpcmpeqw`](vpcmpeqw.md), [`vpcmpeqd`](vpcmpeqd.md) -- compare
  narrower elements.
- [`vpcmpgtq`](vpcmpgtq.md) -- compares signed quadwords for greater than.
