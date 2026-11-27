# `vdivss` -- **V**EX-Encoded **Div**ide **S**calar **S**ingle Precision Floating-Point Values

[DIVSS -- Divide Scalar Single Precision Floating-Point Values](sdm/divss.md)

| Opcode                     | Instruction                               | CPUID              | Description                                                                                                        |
| -------------------------- | ----------------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------------ |
| `VEX.LIG.F3.0F.WIG 5E /r`  | `VDIVSS xmm1, xmm2, xmm3/m32`             | AVX                | Divide low single precision floating-point value in xmm2 by low single precision floating-point value in xmm3/m32. |
| `EVEX.LLIG.F3.0F.W0 5E /r` | `VDIVSS xmm1 {k1}{z}, xmm2, xmm3/m32{er}` | AVX512F OR AVX10.1 | Divide low single precision floating-point value in xmm2 by low single precision floating-point value in xmm3/m32. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vdivss xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             3     2     1     0
xmm2             1     1     1     3
xmm3             2     2     2  0.75
            ------------------------
xmm1             1     1     1     4
```

Lane 0 is the quotient, lanes 1 to 3 are copied from `xmm2`, and the destination register's bits
above 127 are zeroed.

## Related

- [`divss`](divss.md) -- the legacy SSE form.
- [`vdivsd`](vdivsd.md) -- divides the lowest double precision value.
- [`vdivps`](vdivps.md) -- divides every element.
- [`vmulss`](vmulss.md) -- multiplies.
