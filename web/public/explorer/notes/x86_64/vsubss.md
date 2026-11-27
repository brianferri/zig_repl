# `vsubss` -- **V**EX-Encoded **Sub**tract **S**calar **S**ingle Precision Floating-Point Value

[SUBSS -- Subtract Scalar Single Precision Floating-Point Value](sdm/subss.md)

| Opcode                     | Instruction                               | CPUID              | Description                                                                                                                   |
| -------------------------- | ----------------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F3.0F.WIG 5C /r`  | `VSUBSS xmm1,xmm2, xmm3/m32`              | AVX                | Subtract the low single precision floating-point value in xmm3/m32 from xmm2 and store the result in xmm1.                    |
| `EVEX.LLIG.F3.0F.W0 5C /r` | `VSUBSS xmm1 {k1}{z}, xmm2, xmm3/m32{er}` | AVX512F OR AVX10.1 | Subtract the low single precision floating-point value in xmm3/m32 from xmm2 and store the result in xmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vsubss xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             3     2     1     0
xmm2            -1    -2    -3     5
xmm3             7     7     7   5.5
            ------------------------
xmm1            -1    -2    -3  -0.5
```

Lane 0 is the difference, lanes 1 to 3 are copied from `xmm2`, and the destination register's bits
above 127 are zeroed.

## Related

- [`subss`](subss.md) -- the legacy SSE form.
- [`vsubsd`](vsubsd.md) -- the double precision form.
- [`vsubps`](vsubps.md) -- subtracts every element.
- [`vaddss`](vaddss.md) -- adds.
