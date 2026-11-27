# `fprem1` -- IEEE **P**artial **Rem**ainder

[FPREM1 -- Partial Remainder](sdm/fprem1.md)

## Opcodes

| Opcode  | Instruction | Description                                                                  |
| ------- | ----------- | ---------------------------------------------------------------------------- |
| `D9 F5` | `FPREM1`    | Replace ST(0) with the IEEE remainder obtained from dividing ST(0) by ST(1). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "IEEE partial remainder"; the SDM doesn't spell out the leading F or the 1.

Q is the quotient rounded to the nearest integer, so the magnitude of the remainder is at most
half the modulus. Like FPREM, one execution reduces the exponent of ST(0) by at most 63 and sets
C2 while the reduction is incomplete.

For `fprem1` with ST(0) = 18.0 and ST(1) = 5.0:

```
register  before fprem1         after fprem1
R7             5.0  ST(1)            5.0  ST(1)
R6            18.0  ST(0)           -2.0  ST(0)
TOP              6                     6
C2                                     0
C0 C3 C1                           1 0 0
```

18 / 5 = 3.6 rounds to Q = 4, 100B, and 18 - 5 x 4 = -2. FPREM truncates to 3 and leaves 3.0.

## Related

- [`fprem`](fprem.md) -- the 8087 remainder, which truncates the quotient toward zero.
- [`frndint`](frndint.md) -- rounds to an integer.
