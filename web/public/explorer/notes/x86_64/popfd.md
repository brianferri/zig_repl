# `popfd` -- **Pop** **F**lags **D**ouble

[POPF/POPFD/POPFQ -- Pop Stack Into EFLAGS Register](sdm/popf.md)

## Opcodes

| Opcode | Instruction | Description                   |
| ------ | ----------- | ----------------------------- |
| `9D`   | `POPFD`     | Pop top of stack into EFLAGS. |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls POPFD
"pop flags double", and says POPF and POPFD reference the same opcode: POPFD is meant for an
operand-size attribute of 32. The table marks it not encodable in 64-bit mode.

## Related

- [`popf`](popf.md), [`popfq`](popfq.md) -- the same opcode at 16 and 64 bits.
- [`pushfq`](pushfq.md) -- pushes the flags.
