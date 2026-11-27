# `out` -- **Out**put to Port

[OUT -- Output to Port](sdm/out.md)

## Opcodes

| Opcode  | Instruction     | Description                                         |
| ------- | --------------- | --------------------------------------------------- |
| `E6 ib` | `OUT imm8, AL`  | Output byte in AL to I/O port address imm8.         |
| `E7 ib` | `OUT imm8, AX`  | Output word in AX to I/O port address imm8.         |
| `E7 ib` | `OUT imm8, EAX` | Output doubleword in EAX to I/O port address imm8.  |
| `EE`    | `OUT DX, AL`    | Output byte in AL to I/O port address in DX.        |
| `EF`    | `OUT DX, AX`    | Output word in AX to I/O port address in DX.        |
| `EF`    | `OUT DX, EAX`   | Output doubleword in EAX to I/O port address in DX. |

> See the IA-32 Architecture Compatibility section below.

The SDM puts that note on the Opcode column of its table. The section it points to is about the
Pentium processor's EWBE# pin.

## Related

- [`in`](in.md) -- reads from an I/O port.
- [`outs`](outs.md) -- outputs from a string in memory.
