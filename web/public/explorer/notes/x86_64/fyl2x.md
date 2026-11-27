# `fyl2x` -- Compute **Y** * **L**og**2** **X**

[FYL2X -- Compute y * log2x](sdm/fyl2x.md)

## Opcodes

| Opcode  | Instruction | Description                                                        |
| ------- | ----------- | ------------------------------------------------------------------ |
| `D9 F1` | `FYL2X`     | Replace ST(1) with (ST(1) * log2ST(0)) and pop the register stack. |

The name follows the entry title; [Volume
1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.4, lists it as
"y*log2x". The SDM doesn't spell out the leading F.

The SDM gives the logarithm in another base b as log_b x := (log2 b)^-1 * log2 x, so loading
1 / log2 b into ST(1) first computes it in one instruction.

For `fyl2x` with ST(1) = 3.0 and ST(0) = 8.0:

```
register  before fyl2x          after fyl2x
R7             3.0  ST(1)            9.0  ST(0)
R6             8.0  ST(0)          empty
TOP              6                     7
```

3.0 x log2(8.0) = 3.0 x 3 = 9.0 lands in R7, where ST(1) was, and the pop makes it ST(0).

## Related

- [`fyl2xp1`](fyl2xp1.md) -- computes y * log2(x + 1), accurate for x close to 0.
- [`fldln2`](fldln2.md), [`fldlg2`](fldlg2.md) -- push the factors for natural and base-10
  logarithms.
- [`f2xm1`](f2xm1.md) -- the inverse direction, 2^x - 1.
