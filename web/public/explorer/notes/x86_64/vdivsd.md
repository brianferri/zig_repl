# `vdivsd` -- **V**EX-Encoded **Div**ide **S**calar **D**ouble Precision Floating-Point Value

[DIVSD -- Divide Scalar Double Precision Floating-Point Value](sdm/divsd.md)

| Opcode                     | Instruction                               | CPUID              | Description                                                                                                        |
| -------------------------- | ----------------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------------ |
| `VEX.LIG.F2.0F.WIG 5E /r`  | `VDIVSD xmm1, xmm2, xmm3/m64`             | AVX                | Divide low double precision floating-point value in xmm2 by low double precision floating-point value in xmm3/m64. |
| `EVEX.LLIG.F2.0F.W1 5E /r` | `VDIVSD xmm1 {k1}{z}, xmm2, xmm3/m64{er}` | AVX512F OR AVX10.1 | Divide low double precision floating-point value in xmm2 by low double precision floating-point value in xmm3/m64. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vdivsd xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             1     0
xmm2             1   -10
xmm3             1     4
            ------------
xmm1             1  -2.5
```

Lane 0 is the quotient, lane 1 is copied from `xmm2`, and the destination register's bits above 127
are zeroed.

## Related

- [`divsd`](divsd.md) -- the legacy SSE2 form.
- [`vdivss`](vdivss.md) -- divides the lowest single precision value.
- [`vdivpd`](vdivpd.md) -- divides every element.
- [`vmulsd`](vmulsd.md) -- multiplies.
