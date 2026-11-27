# `sldt` -- **S**tore **L**ocal **D**escriptor **T**able Register

[SLDT -- Store Local Descriptor Table Register](sdm/sldt.md)

## Opcodes

| Opcode     | Instruction  | Description                                 |
| ---------- | ------------ | ------------------------------------------- |
| `0F 00 /0` | `SLDT r/m16` | Stores segment selector from LDTR in r/m16. |

## Related

- [`lldt`](lldt.md) -- loads the register.
- [`sidt`](sidt.md) -- stores the interrupt descriptor table register.
- [`str`](str.md) -- stores the task register.
