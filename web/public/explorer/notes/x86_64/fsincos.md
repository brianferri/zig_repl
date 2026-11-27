# `fsincos` -- **Sin**e and **Cos**ine

[FSINCOS -- Sine and Cosine](sdm/fsincos.md)

## Opcodes

| Opcode  | Instruction | Description                                                                                                                             |
| ------- | ----------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `D9 FB` | `FSINCOS`   | Compute the sine and cosine of ST(0); replace ST(0) with the approximate sine, and push the approximate cosine onto the register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.4, lists it
as "Sine and cosine"; the SDM doesn't spell out the leading F.

For `fsincos` with ST(0) = 0.5, the physical registers on the left with R7 on top, values rounded
here to six decimal places:

```
register  before fsincos        after fsincos
R7             0.5  ST(0)       0.479426  ST(1)
R6           empty              0.877583  ST(0)
TOP              7                     6
```

The sine replaces 0.5 in R7, and the cosine is pushed into R6.

## Related

- [`fsin`](fsin.md) -- computes only the sine.
- [`fcos`](fcos.md) -- computes only the cosine.
- [`fptan`](fptan.md) -- computes the tangent.
