# `lldt` -- **L**oad **L**ocal **D**escriptor **T**able Register

[LLDT -- Load Local Descriptor Table Register](sdm/lldt.md)

## Opcodes

| Opcode     | Instruction  | Description                                |
| ---------- | ------------ | ------------------------------------------ |
| `0F 00 /2` | `LLDT r/m16` | Load LDTR using segment selector in r/m16. |

## Related

- [`sldt`](sldt.md) -- stores the local descriptor table register.
- [`lgdt`](lgdt.md) -- loads the global descriptor table register.
- [`ltr`](ltr.md) -- loads the task register.
