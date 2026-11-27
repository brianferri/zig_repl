# `vcmpps` -- **V**EX-Encoded **C**o**mp**are **P**acked **S**ingle Precision Floating-Point Values

[CMPPS -- Compare Packed Single Precision Floating-Point Values](sdm/cmpps.md)

## Opcodes

| Opcode                    | Instruction                                           | CPUID                             | Description                                                                                                                                                                                      |
| ------------------------- | ----------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.0F.WIG C2 /r ib` | `VCMPPS xmm1, xmm2, xmm3/m128, imm8`                  | AVX                               | Compare packed single precision floating-point values in xmm3/m128 and xmm2 using bits 4:0 of imm8 as a comparison predicate.                                                                    |
| `VEX.256.0F.WIG C2 /r ib` | `VCMPPS ymm1, ymm2, ymm3/m256, imm8`                  | AVX                               | Compare packed single precision floating-point values in ymm3/m256 and ymm2 using bits 4:0 of imm8 as a comparison predicate.                                                                    |
| `EVEX.128.0F.W0 C2 /r ib` | `VCMPPS k1 {k2}, xmm2, xmm3/m128/m32bcst, imm8`       | (AVX512VL AND AVX512F) OR AVX10.1 | Compare packed single precision floating-point values in xmm3/m128/m32bcst and xmm2 using bits 4:0 of imm8 as a comparison predicate with writemask k2 and leave the result in mask register k1. |
| `EVEX.256.0F.W0 C2 /r ib` | `VCMPPS k1 {k2}, ymm2, ymm3/m256/m32bcst, imm8`       | (AVX512VL AND AVX512F) OR AVX10.1 | Compare packed single precision floating-point values in ymm3/m256/m32bcst and ymm2 using bits 4:0 of imm8 as a comparison predicate with writemask k2 and leave the result in mask register k1. |
| `EVEX.512.0F.W0 C2 /r ib` | `VCMPPS k1 {k2}, zmm2, zmm3/m512/m32bcst {sae}, imm8` | AVX512F OR AVX10.1                | Compare packed single precision floating-point values in zmm3/m512/m32bcst and zmm2 using bits 4:0 of imm8 as a comparison predicate with writemask k2 and leave the result in mask register k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The legacy form reads bits 2:0 of the immediate as the predicate; the VEX and EVEX forms read
bits 4:0.

For `vcmpps xmm1, xmm2, xmm3, imm8`, lane 0 on the right, under four of the predicates only the
VEX and EVEX forms can pick, every lane becomes all ones (true) or all zeros (false), in hex:

```
lane                          3         2         1         0
xmm2                        NaN         3         2         1
xmm3                          1         2         2         2
                     ----------------------------------------
imm8 08h EQ_UQ         ffffffff  00000000  ffffffff  00000000
imm8 0Ch NEQ_OQ        00000000  ffffffff  00000000  ffffffff
imm8 0Dh GE_OS         00000000  ffffffff  ffffffff  00000000
imm8 0Eh GT_OS         00000000  ffffffff  00000000  00000000
```

EQ_UQ is true for the unordered NaN lane and NEQ_OQ false: the opposite of EQ_OQ and NEQ_UQ, the
predicates 00h and 04h.

## Related

- [`cmpps`](cmpps.md) -- the legacy SSE form.
- [`vcmppd`](vcmppd.md) -- compares double precision values.
- [`vcmpss`](vcmpss.md) -- compares only the lowest element.
- [`vcomiss`](vcomiss.md) -- compares the lowest element into EFLAGS.
