# `fpatan` -- **P**artial **A**rc**tan**gent

[FPATAN -- Partial Arctangent](sdm/fpatan.md)

## Opcodes

| Opcode  | Instruction | Description                                                        |
| ------- | ----------- | ------------------------------------------------------------------ |
| `D9 F3` | `FPATAN`    | Replace ST(1) with arctan(ST(1)/ST(0)) and pop the register stack. |

> 1. See IA-32 Architecture Compatibility section below.

The entry's Opcode column carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.4, lists it
as "Partial arctangent"; the SDM doesn't spell out the leading F.

For `fpatan` with ST(1) = 1.0 and ST(0) = -1.0, the point (-1, 1), values rounded here to six
decimal places:

```
register  before fpatan         after fpatan
R7             1.0  ST(1)       2.356194  ST(0)
R6            -1.0  ST(0)          empty
TOP              6                     7
```

The point lies in the second quadrant, so the angle is 3pi/4; it lands in R7, where ST(1) was, and
the pop makes it ST(0).

## Related

- [`fptan`](fptan.md) -- computes the tangent.
- [`fsin`](fsin.md), [`fcos`](fcos.md), [`fsincos`](fsincos.md) -- compute sine and cosine.
