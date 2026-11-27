# `lidt` -- **L**oad **I**nterrupt **D**escriptor **T**able Register

[LGDT/LIDT -- Load Global/Interrupt Descriptor Table Register](sdm/lgdt.md)

## Opcodes

| Opcode     | Instruction   | Description       |
| ---------- | ------------- | ----------------- |
| `0F 01 /3` | `LIDT m16&32` | Load m into IDTR. |
| `0F 01 /3` | `LIDT m16&64` | Load m into IDTR. |

The SDM marks the first form not encodable in 64-bit mode and the second outside it.

## Related

- [`sidt`](sidt.md) -- stores the interrupt descriptor table register.
- [`lgdt`](lgdt.md) -- loads the global descriptor table register.
- [`int`](int.md) -- calls a handler through the table IDTR points to.
