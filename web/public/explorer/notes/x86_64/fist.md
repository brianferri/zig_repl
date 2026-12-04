# `fist` -- **I**nteger **St**ore

[FIST/FISTP -- Store Integer](sdm/fist.md)

## Opcodes

| Opcode  | Instruction   | Description            |
| ------- | ------------- | ---------------------- |
| `DF /2` | `FIST m16int` | Store ST(0) in m16int. |
| `DB /2` | `FIST m32int` | Store ST(0) in m32int. |

The SDM doesn't spell out the leading F. The entry says how a fraction is handled:

> If the source value is a non-integral value, it is rounded to an integer value, according to the
> rounding mode specified by the RC field of the FPU control word.

For `fist dword ptr [m]` with ST(0) = 2.5 and the default control word 037FH, which rounds to
nearest:

```
register  before fist           after fist
R7             2.5  ST(0)            2.5  ST(0)
TOP              7                     7
m32int                                 2
```

2.5 lies halfway between 2 and 3, and round to nearest takes the even one; ST(0) still contains 2.5.

## Related

- [`fistp`](fistp.md) -- stores and pops, and also stores quadwords.
- [`fild`](fild.md) -- loads an integer.
- [`fst`](fst.md) -- stores a floating-point value.
