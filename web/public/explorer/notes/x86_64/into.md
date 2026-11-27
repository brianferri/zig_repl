# `into` -- Call to **Int**errupt Procedure if **O**verflow

[INT n/INTO/INT3/INT1 -- Call to Interrupt Procedure](sdm/int.md)

## Opcodes

| Opcode | Instruction | Description                                   |
| ------ | ----------- | --------------------------------------------- |
| `CE`   | `INTO`      | Generate overflow trap if overflow flag is 1. |

The entry calls INTO "a special mnemonic for calling overflow exception (#OF), exception 4", and
the table row gives the condition. The SDM marks it invalid in 64-bit mode.

## Related

- [`jo`](jo.md) -- jumps when the overflow flag is 1.
- [`int`](int.md) -- interrupts with any vector.
- [`bound`](bound.md) -- raises an exception when an index is out of bounds.
