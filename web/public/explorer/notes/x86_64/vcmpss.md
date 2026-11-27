# `vcmpss` -- **V**EX-Encoded **C**o**mp**are **S**calar **S**ingle Precision Floating-Point Value

[CMPSS -- Compare Scalar Single Precision Floating-Point Value](sdm/cmpss.md)

## Opcodes

| Opcode                        | Instruction                                 | CPUID              | Description                                                                                                                                                                       |
| ----------------------------- | ------------------------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F3.0F.WIG C2 /r ib`  | `VCMPSS xmm1, xmm2, xmm3/m32, imm8`         | AVX                | Compare low single precision floating-point value in xmm3/m32 and xmm2 using bits 4:0 of imm8 as comparison predicate.                                                            |
| `EVEX.LLIG.F3.0F.W0 C2 /r ib` | `VCMPSS k1 {k2}, xmm2, xmm3/m32{sae}, imm8` | AVX512F OR AVX10.1 | Compare low single precision floating-point value in xmm3/m32 and xmm2 using bits 4:0 of imm8 as comparison predicate with writemask k2 and leave the result in mask register k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vcmpss xmm1, xmm2, xmm3, 0Eh` (GT_OS, greater than), the mask in hex, lane 0 on the right:

```
lane                 3         2         1         0
xmm2                a3        a2        a1       2.5
xmm3                b3        b2        b1       1.5
            ----------------------------------------
xmm1                a3        a2        a1  ffffffff
```

Lane 0 becomes all ones because 2.5 > 1.5, lanes 1 to 3 come from `xmm2`, and the bits of `ymm1`
above 127 are zeroed.

## Related

- [`cmpss`](cmpss.md) -- the legacy SSE form.
- [`vcmpsd`](vcmpsd.md) -- compares the lowest double precision value.
- [`vcmpps`](vcmpps.md) -- compares every element.
- [`vcomiss`](vcomiss.md) -- compares the lowest element into EFLAGS.
- [`vucomiss`](vucomiss.md) -- the same, signaling invalid only for an SNaN.
