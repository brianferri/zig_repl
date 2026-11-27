# `vcmpsd` -- **V**EX-Encoded **C**o**mp**are **S**calar **D**ouble Precision Floating-Point Value

[CMPSD -- Compare Scalar Double Precision Floating-Point Value](sdm/cmpsd.md)

## Opcodes

| Opcode                        | Instruction                                 | CPUID              | Description                                                                                                                                                                       |
| ----------------------------- | ------------------------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F2.0F.WIG C2 /r ib`  | `VCMPSD xmm1, xmm2, xmm3/m64, imm8`         | AVX                | Compare low double precision floating-point value in xmm3/m64 and xmm2 using bits 4:0 of imm8 as comparison predicate.                                                            |
| `EVEX.LLIG.F2.0F.W1 C2 /r ib` | `VCMPSD k1 {k2}, xmm2, xmm3/m64{sae}, imm8` | AVX512F OR AVX10.1 | Compare low double precision floating-point value in xmm3/m64 and xmm2 using bits 4:0 of imm8 as comparison predicate with writemask k2 and leave the result in mask register k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vcmpsd xmm1, xmm2, xmm3, 0Dh` (GE_OS, greater than or equal), the mask in hex, lane 0 on the
right:

```
lane                         1                 0
xmm2                        a1                 1
xmm3                        b1                 1
            ------------------------------------
xmm1                        a1  ffffffffffffffff
```

Lane 0 becomes all ones because 1 >= 1, lane 1 comes from `xmm2`, and the bits of `ymm1` above 127
are zeroed.

## Related

- [`cmpsd`](cmpsd.md) -- the legacy SSE2 form, a mnemonic the string compare also uses.
- [`vcmpss`](vcmpss.md) -- compares the lowest single precision value.
- [`vcmppd`](vcmppd.md) -- compares every element.
- [`vcomisd`](vcomisd.md) -- compares the lowest element into EFLAGS.
- [`vucomisd`](vucomisd.md) -- the same, signaling invalid only for an SNaN.
