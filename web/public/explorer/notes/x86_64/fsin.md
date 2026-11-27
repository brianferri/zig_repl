# `fsin` -- **Sin**e

[FSIN -- Sine](sdm/fsin.md)

## Opcodes

| Opcode  | Instruction | Description                                     |
| ------- | ----------- | ----------------------------------------------- |
| `D9 FE` | `FSIN`      | Replace ST(0) with the approximate of its sine. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.4, lists it
as "Sine"; the SDM doesn't spell out the leading F.

A source outside -2^63 to +2^63 leaves ST(0) unchanged and sets C2. The SDM recommends reducing
arguments in software below 3pi/4 in absolute value for accurate results.

## Related

- [`fcos`](fcos.md) -- computes the cosine.
- [`fsincos`](fsincos.md) -- computes both at once.
- [`fptan`](fptan.md), [`fpatan`](fpatan.md) -- tangent and arctangent.
- [`fprem1`](fprem1.md) -- reduces an argument by a modulus.
