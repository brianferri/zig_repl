# `fabs` -- **Abs**olute Value

[FABS -- Absolute Value](sdm/fabs.md)

## Opcodes

| Opcode  | Instruction | Description                         |
| ------- | ----------- | ----------------------------------- |
| `D9 E1` | `FABS`      | Replace ST with its absolute value. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Absolute value"; the SDM doesn't spell out the leading F.

## Related

- [`fchs`](fchs.md) -- flips the sign bit where this one clears it.
