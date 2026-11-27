# `lmsw` -- **L**oad **M**achine **S**tatus **W**ord

[LMSW -- Load Machine Status Word](sdm/lmsw.md)

## Opcodes

| Opcode     | Instruction  | Description                                |
| ---------- | ------------ | ------------------------------------------ |
| `0F 01 /6` | `LMSW r/m16` | Loads r/m16 in machine status word of CR0. |

## Related

- [`smsw`](smsw.md) -- stores the machine status word.
- [`clts`](clts.md) -- clears the TS flag in CR0.
