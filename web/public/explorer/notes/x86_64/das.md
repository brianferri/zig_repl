# `das` -- **D**ecimal **A**djust AL After **S**ubtraction

[DAS -- Decimal Adjust AL After Subtraction](sdm/das.md)

## Opcodes

| Opcode | Instruction | Description                          |
| ------ | ----------- | ------------------------------------ |
| `2F`   | `DAS`       | Decimal adjust AL after subtraction. |

The SDM marks it invalid in 64-bit mode.

## Related

- [`daa`](daa.md) -- adjusts after an addition.
- [`aas`](aas.md) -- adjusts unpacked BCD after a subtraction.
- [`sub`](sub.md) -- the subtraction it follows.
