# `aad` -- **A**SCII **A**djust AX Before **D**ivision

[AAD -- ASCII Adjust AX Before Division](sdm/aad.md)

## Opcodes

| Opcode  | Instruction | Description                                    |
| ------- | ----------- | ---------------------------------------------- |
| `D5 0A` | `AAD`       | ASCII adjust AX before division.               |
| `D5 ib` | `AAD imm8`  | Adjust AX before division to number base imm8. |

The SDM marks both forms invalid in 64-bit mode.

## Related

- [`aam`](aam.md) -- adjusts after a multiplication.
- [`aaa`](aaa.md), [`aas`](aas.md) -- adjust after an addition and a subtraction.
- [`div`](div.md) -- the division it precedes.
