# `clts` -- **Cl**ear **T**ask-**S**witched Flag in CR0

[CLTS -- Clear Task-Switched Flag in CR0](sdm/clts.md)

## Opcodes

| Opcode  | Instruction | Description            |
| ------- | ----------- | ---------------------- |
| `0F 06` | `CLTS`      | Clears TS flag in CR0. |

## Related

- [`lmsw`](lmsw.md) -- loads the low bits of CR0, TS among them.
- [`smsw`](smsw.md) -- stores the low bits of CR0.
