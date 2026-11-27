# `aam` -- **A**SCII **A**djust AX After **M**ultiply

[AAM -- ASCII Adjust AX After Multiply](sdm/aam.md)

## Opcodes

| Opcode  | Instruction | Description                                   |
| ------- | ----------- | --------------------------------------------- |
| `D4 0A` | `AAM`       | ASCII adjust AX after multiply.               |
| `D4 ib` | `AAM imm8`  | Adjust AX after multiply to number base imm8. |

The SDM marks both forms invalid in 64-bit mode.

## Related

- [`aad`](aad.md) -- adjusts before a division.
- [`aaa`](aaa.md), [`aas`](aas.md) -- adjust after an addition and a subtraction.
- [`mul`](mul.md) -- the multiplication it follows.
