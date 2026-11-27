# `fistp` -- **I**nteger **St**ore and **P**op

[FIST/FISTP -- Store Integer](sdm/fist.md)

## Opcodes

| Opcode  | Instruction    | Description                                   |
| ------- | -------------- | --------------------------------------------- |
| `DF /3` | `FISTP m16int` | Store ST(0) in m16int and pop register stack. |
| `DB /3` | `FISTP m32int` | Store ST(0) in m32int and pop register stack. |
| `DF /7` | `FISTP m64int` | Store ST(0) in m64int and pop register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.1, lists it
as "Store integer and pop"; the SDM doesn't spell out the leading F. The entry says how a fraction
is handled:

> If the source value is a non-integral value, it is rounded to an integer value, according to the
> rounding mode specified by the RC field of the FPU control word.

For `fistp dword ptr [m]` with 2.0 loaded and then 3.5, under the default control word 037FH, which
rounds to nearest:

```
register  before fistp          after fistp
R7             2.0  ST(1)            2.0  ST(0)
R6             3.5  ST(0)          empty
TOP              6                     7
m32int                                 4
```

3.5 lies halfway between 3 and 4, and round to nearest takes the even one. The pop marks R6 empty
and adds 1 to TOP.

## Related

- [`fist`](fist.md) -- the same store, leaving the register stack as it was.
- [`fisttp`](fisttp.md) -- stores using truncation (chop) as the rounding mode, and pops.
- [`fild`](fild.md) -- loads an integer.
- [`fstp`](fstp.md) -- stores a floating-point value and pops.
