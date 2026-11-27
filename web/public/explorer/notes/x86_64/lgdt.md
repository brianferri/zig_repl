# `lgdt` -- **L**oad **G**lobal **D**escriptor **T**able Register

[LGDT/LIDT -- Load Global/Interrupt Descriptor Table Register](sdm/lgdt.md)

## Opcodes

| Opcode     | Instruction   | Description       |
| ---------- | ------------- | ----------------- |
| `0F 01 /2` | `LGDT m16&32` | Load m into GDTR. |
| `0F 01 /2` | `LGDT m16&64` | Load m into GDTR. |

The SDM marks the first form not encodable in 64-bit mode and the second outside it.

## Related

- [`lidt`](lidt.md) -- loads the interrupt descriptor table register, the same opcode with /3.
- [`sidt`](sidt.md), [`sldt`](sldt.md) -- store the interrupt and local descriptor table
  registers.
- [`lldt`](lldt.md) -- loads the local descriptor table register.
- [`ltr`](ltr.md) -- loads the task register.
