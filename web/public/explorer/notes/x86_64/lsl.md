# `lsl` -- **L**oad **S**egment **L**imit

[LSL -- Load Segment Limit](sdm/lsl.md)

## Opcodes

| Opcode             | Instruction        | Description                                   |
| ------------------ | ------------------ | --------------------------------------------- |
| `0F 03 /r`         | `LSL r16, r16/m16` | Load segment limit from specified descriptor. |
| `0F 03 /r`         | `LSL r32, r32/m16` | Load segment limit from specified descriptor. |
| `REX.W + 0F 03 /r` | `LSL r64, r32/m16` | Load segment limit from specified descriptor. |

> Regardless of operand size, only bits 15:0 of a register operand are used. Other bits are
> ignored.

The first two rows carry that note in the SDM.

## Related

- [`lar`](lar.md) -- loads the access rights from the same descriptor.
- [`verr`](verr.md), [`verw`](verw.md) -- check whether a segment can be read or written.
