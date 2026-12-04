# `fptan` -- **P**artial **Tan**gent

[FPTAN -- Partial Tangent](sdm/fptan.md)

## Opcodes

| Opcode  | Instruction | Description                                                               |
| ------- | ----------- | ------------------------------------------------------------------------- |
| `D9 F2` | `FPTAN`     | Replace ST(0) with its approximate tangent and push 1 onto the FPU stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.4, lists it
as "Partial tangent"; the SDM doesn't spell out the leading F.

The pushed 1.0 is there for compatibility with the 8087 and Intel287; the SDM points out that an
FDIVR after it computes the cotangent.

For `fptan` with ST(0) = 0.5, the physical registers on the left with R7 on top, values rounded here
to six decimal places:

```
register  before fptan          after fptan
R7             0.5  ST(0)       0.546302  ST(1)
R6           empty                   1.0  ST(0)
TOP              7                     6
```

The tangent replaces 0.5 in R7, and the pushed 1.0 lands in R6.

## Related

- [`fpatan`](fpatan.md) -- computes the arctangent.
- [`fsin`](fsin.md), [`fcos`](fcos.md), [`fsincos`](fsincos.md) -- compute sine and cosine.
- [`fdivr`](fdivr.md) -- divides in reverse, turning the tangent into a cotangent.
