# `sidt` -- **S**tore **I**nterrupt **D**escriptor **T**able Register

[SIDT -- Store Interrupt Descriptor Table Register](sdm/sidt.md)

## Opcodes

| Opcode     | Instruction | Description      |
| ---------- | ----------- | ---------------- |
| `0F 01 /1` | `SIDT m`    | Store IDTR to m. |

> See the IA-32 Architecture Compatibility section below.

The SDM puts that note on the Opcode column of its table. That section says the Intel 286 fills the
upper 8 bits of the 16-bit form with 1s, and later processor generations fill them with 0s.

## Related

- [`lidt`](lidt.md) -- loads the register.
- [`sldt`](sldt.md) -- stores the local descriptor table register.
- [`str`](str.md) -- stores the task register.
