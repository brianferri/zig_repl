# `vsubsd` -- **V**EX-Encoded **Sub**tract **S**calar **D**ouble Precision Floating-Point Value

[SUBSD -- Subtract Scalar Double Precision Floating-Point Value](sdm/subsd.md)

| Opcode                     | Instruction                               | CPUID              | Description                                                                                                                   |
| -------------------------- | ----------------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F2.0F.WIG 5C /r`  | `VSUBSD xmm1,xmm2, xmm3/m64`              | AVX                | Subtract the low double precision floating-point value in xmm3/m64 from xmm2 and store the result in xmm1.                    |
| `EVEX.LLIG.F2.0F.W1 5C /r` | `VSUBSD xmm1 {k1}{z}, xmm2, xmm3/m64{er}` | AVX512F OR AVX10.1 | Subtract the low double precision floating-point value in xmm3/m64 from xmm2 and store the result in xmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vsubsd xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane              1      0
xmm2              2    0.5
xmm3              1   0.75
            --------------
xmm1              2  -0.25
```

Lane 0 is the difference, lane 1 is copied from `xmm2`, and the destination register's bits above
127 are zeroed.

## Related

- [`subsd`](subsd.md) -- the legacy SSE2 form.
- [`vsubss`](vsubss.md) -- the single precision form.
- [`vsubpd`](vsubpd.md) -- subtracts every element.
- [`vaddsd`](vaddsd.md) -- adds.
