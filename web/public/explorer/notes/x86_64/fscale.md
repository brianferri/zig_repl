# `fscale` -- **Scale** by Power of Two

[FSCALE -- Scale](sdm/fscale.md)

## Opcodes

| Opcode  | Instruction | Description           |
| ------- | ----------- | --------------------- |
| `D9 FD` | `FSCALE`    | Scale ST(0) by ST(1). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Scale by power of two"; the SDM doesn't spell out the leading F.

The SDM's operation is ST(0) := ST(0) * 2^RoundTowardZero(ST(1)).

For `fscale` with ST(0) = 1.5 and ST(1) = -2.5:

```
register  before fscale         after fscale
R7            -2.5  ST(1)           -2.5  ST(1)
R6             1.5  ST(0)          0.375  ST(0)
TOP              6                     6
```

-2.5 rounds toward zero to -2, and 1.5 x 2^-2 = 0.375. ST(1) stays on the stack.

## Related

- [`fxtract`](fxtract.md) -- splits a value into the exponent and significand this one recombines.
- [`f2xm1`](f2xm1.md) -- computes 2^x - 1 for x between -1.0 and +1.0.
