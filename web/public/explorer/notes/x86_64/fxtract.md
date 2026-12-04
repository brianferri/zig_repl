# `fxtract` -- E**xtract** Exponent and Significand

[FXTRACT -- Extract Exponent and Significand](sdm/fxtract.md)

## Opcodes

| Opcode  | Instruction | Description                                                                                                                       |
| ------- | ----------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `D9 F4` | `FXTRACT`   | Separate value in ST(0) into exponent and significand, store exponent in ST(0), and push the significand onto the register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Extract exponent and significand"; the SDM doesn't spell out the leading F.

After it runs, ST(0) contains the significand with a true exponent of zero and ST(1) contains the
original true (unbiased) exponent, both as floating-point values.

For `fxtract` with ST(0) = 12.0, which is 1.5 x 2^3:

```
register  before fxtract        after fxtract
R7            12.0  ST(0)            3.0  ST(1)
R6           empty                   1.5  ST(0)
TOP              7                     6
```

The exponent 3 replaces 12.0 in R7, and the significand 1.5 is pushed into R6.

## Related

- [`fscale`](fscale.md) -- recombines the two, reversing this instruction.
- [`fyl2x`](fyl2x.md) -- the base-2 logarithm.
