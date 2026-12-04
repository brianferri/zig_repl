# `frndint` -- **R**ou**nd** to **Int**eger

[FRNDINT -- Round to Integer](sdm/frndint.md)

## Opcodes

| Opcode  | Instruction | Description                |
| ------- | ----------- | -------------------------- |
| `D9 FC` | `FRNDINT`   | Round ST(0) to an integer. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Round to integer"; the SDM doesn't spell out the leading F.

The direction follows the RC field of the FPU control word, so the same instruction rounds to
nearest, down, up or toward zero depending on how that field was loaded.

## Related

- [`fldcw`](fldcw.md) -- loads the control word that contains the RC field.
- [`fist`](fist.md), [`fistp`](fistp.md) -- store as an integer, rounding the same way.
- [`fisttp`](fisttp.md) -- stores as an integer, truncating.
- [`fprem1`](fprem1.md) -- the IEEE remainder.
