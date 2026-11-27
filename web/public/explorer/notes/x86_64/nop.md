# `nop` -- **N**o **Op**eration

[NOP -- No Operation](sdm/nop.md)

## Opcodes

| Opcode        | Instruction | Description                          |
| ------------- | ----------- | ------------------------------------ |
| `NP 90`       | `NOP`       | One byte no-operation instruction.   |
| `NP 0F 1F /0` | `NOP r/m16` | Multi-byte no-operation instruction. |
| `NP 0F 1F /0` | `NOP r/m32` | Multi-byte no-operation instruction. |

## Related

- [`pause`](pause.md) -- a hint for spin-wait loops.
- [`fnop`](fnop.md) -- the x87 FPU's no operation.
