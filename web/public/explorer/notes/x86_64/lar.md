# `lar` -- **L**oad **A**ccess **R**ights

[LAR -- Load Access Rights](sdm/lar.md)

## Opcodes

| Opcode            | Instruction        | Description                                   |
| ----------------- | ------------------ | --------------------------------------------- |
| `0F 02 /r`        | `LAR r16, r16/m16` | Load access rights from specified descriptor. |
| `0F 02 /r`        | `LAR r32, r32/m16` | Load access rights from specified descriptor. |
| `REX.W + 0F 02/r` | `LAR r32, r64/m16` | Load access rights from specified descriptor. |

> Regardless of operand size, only bits 15:0 of a register source operand are used. Other bits
> are ignored.

The last two rows carry that note in the SDM.

## Related

- [`lsl`](lsl.md) -- loads the segment limit from the same descriptor.
- [`verr`](verr.md), [`verw`](verw.md) -- check whether a segment can be read or written.
- [`arpl`](arpl.md) -- adjusts the RPL field of a segment selector.
