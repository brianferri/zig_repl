# `fsqrt` -- **Sq**uare **R**oo**t**

[FSQRT -- Square Root](sdm/fsqrt.md)

## Opcodes

| Opcode  | Instruction | Description                                                   |
| ------- | ----------- | ------------------------------------------------------------- |
| `D9 FA` | `FSQRT`     | Computes square root of ST(0) and stores the result in ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Square root"; the SDM doesn't spell out the leading F.

## Related

- [`sqrtsd`](sqrtsd.md), [`sqrtss`](sqrtss.md) -- the SSE square roots.
- [`fabs`](fabs.md) -- the absolute value.
- [`fyl2x`](fyl2x.md) -- the base-2 logarithm.
