# `f2xm1` -- Compute **2** to the Power **X** **M**inus **1**

[F2XM1 -- Compute 2^x-1](sdm/f2xm1.md)

## Opcodes

| Opcode  | Instruction | Description                       |
| ------- | ----------- | --------------------------------- |
| `D9 F0` | `F2XM1`     | Replace ST(0) with (2^ST(0) - 1). |

The entry's description reads "2 to the power of the source operand minus 1", which gives the X
and the M; the SDM doesn't spell out the leading F.

## Related

- [`fyl2x`](fyl2x.md) -- computes y * log2(x), the exponent in the entry's formula
  x^y := 2^(y * log2x) for bases other than 2.
- [`fscale`](fscale.md) -- scales by a power of two.
