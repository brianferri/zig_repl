# `fyl2xp1` -- Compute **Y** * **L**og**2**(**X** + **1**)

[FYL2XP1 -- Compute y * log2(x +1)](sdm/fyl2xp1.md)

## Opcodes

| Opcode  | Instruction | Description                                                              |
| ------- | ----------- | ------------------------------------------------------------------------ |
| `D9 F9` | `FYL2XP1`   | Replace ST(1) with ST(1) * log2(ST(0) + 1.0) and pop the register stack. |

The name follows the entry title; [Volume
1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.4, lists it as
"y*log2(x+1)". The SDM doesn't spell out the leading F or the P.

The SDM recommends it for values of ST(0) close to 0, where it retains more significant digits than
passing (x+1) to FYL2X.

For `fyl2xp1` with ST(1) = 4.0 and ST(0) = 0.25, values rounded here to six decimal places:

```
register  before fyl2xp1        after fyl2xp1
R7             4.0  ST(1)       1.287712  ST(0)
R6            0.25  ST(0)          empty
TOP              6                     7
```

4.0 x log2(1.25) lands in R7, where ST(1) was, and the pop makes it ST(0).

## Related

- [`fyl2x`](fyl2x.md) -- computes y * log2(x).
- [`f2xm1`](f2xm1.md) -- the inverse direction, 2^x - 1.
