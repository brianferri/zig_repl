# `ltr` -- **L**oad **T**ask **R**egister

[LTR -- Load Task Register](sdm/ltr.md)

## Opcodes

| Opcode     | Instruction | Description                              |
| ---------- | ----------- | ---------------------------------------- |
| `0F 00 /3` | `LTR r/m16` | Load TR using segment selector in r/m16. |

## Related

- [`str`](str.md) -- stores the task register.
- [`lldt`](lldt.md) -- loads the local descriptor table register.
- [`lgdt`](lgdt.md) -- loads the global descriptor table register.
