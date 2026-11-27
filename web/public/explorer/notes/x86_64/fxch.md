# `fxch` -- E**xch**ange Register Contents

[FXCH -- Exchange Register Contents](sdm/fxch.md)

## Opcodes

| Opcode    | Instruction  | Description                               |
| --------- | ------------ | ----------------------------------------- |
| `D9 C8+i` | `FXCH ST(i)` | Exchange the contents of ST(0) and ST(i). |
| `D9 C9`   | `FXCH`       | Exchange the contents of ST(0) and ST(1). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.1, lists it
as "Exchange registers"; the SDM doesn't spell out the leading F.

Some floating-point instructions operate only on values in ST(0); FXCH brings another register to
the top of the stack for them.

For `fxch st(1)` with 2.0 loaded and then 8.0, the physical registers on the left with R7 on top:

```
register  before fxch           after fxch
R7             2.0  ST(1)            8.0  ST(1)
R6             8.0  ST(0)            2.0  ST(0)
TOP              6                     6
```

The two values trade registers; TOP stays at 6.

## Related

- [`xchg`](xchg.md) -- the general-purpose exchange.
- [`fld`](fld.md) -- pushes a copy of a register onto the stack.
