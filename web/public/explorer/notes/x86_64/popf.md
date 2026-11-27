# `popf` -- **Pop** **F**lags

[POPF/POPFD/POPFQ -- Pop Stack Into EFLAGS Register](sdm/popf.md)

## Opcodes

| Opcode | Instruction | Description                                    |
| ------ | ----------- | ---------------------------------------------- |
| `9D`   | `POPF`      | Pop top of stack into lower 16 bits of EFLAGS. |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls POPF
"pop flags", and says POPF and POPFD reference the same opcode: POPF is meant for an operand-size
attribute of 16.

## Related

- [`popfd`](popfd.md), [`popfq`](popfq.md) -- the same opcode at 32 and 64 bits.
- [`pushfq`](pushfq.md) -- pushes the flags.
- [`sahf`](sahf.md) -- loads five of the flags from AH.
