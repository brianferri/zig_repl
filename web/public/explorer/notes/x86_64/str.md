# `str` -- **S**tore **T**ask **R**egister

[STR -- Store Task Register](sdm/str.md)

## Opcodes

| Opcode     | Instruction | Description                               |
| ---------- | ----------- | ----------------------------------------- |
| `0F 00 /1` | `STR r/m16` | Stores segment selector from TR in r/m16. |

## Related

- [`ltr`](ltr.md) -- loads the task register.
- [`sldt`](sldt.md) -- stores the local descriptor table register.
