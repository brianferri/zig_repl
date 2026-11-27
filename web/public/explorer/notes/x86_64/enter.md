# `enter` -- Make Stack Frame for Procedure Parameters

[ENTER -- Make Stack Frame for Procedure Parameters](sdm/enter.md)

## Opcodes

| Opcode     | Instruction         | Description                                                 |
| ---------- | ------------------- | ----------------------------------------------------------- |
| `C8 iw 00` | `ENTER imm16, 0`    | Create a stack frame for a procedure.                       |
| `C8 iw 01` | `ENTER imm16,1`     | Create a stack frame with a nested pointer for a procedure. |
| `C8 iw ib` | `ENTER imm16, imm8` | Create a stack frame with nested pointers for a procedure.  |

The mnemonic is the plain word; the SDM doesn't expand it. The entry says ENTER "is typically the
first instruction in a procedure", and LEAVE releases the frame at its end.

For `enter 16, 0` at the start of a procedure, right after the `call` that pushed its return
address, higher addresses on top and each address counted from `rsp` before the ENTER:

```
address    before enter 16, 0         after enter 16, 0
rsp        return address   <- rsp    return address
rsp - 8                               rbp's old value     <- rbp
rsp - 16                              locals
rsp - 24                              locals              <- rsp
```

ENTER pushes `rbp`, points `rbp` at that saved copy, and subtracts 16 from `rsp`, which leaves 16
bytes for the locals between the two.

## Related

- [`leave`](leave.md) -- releases the frame ENTER set up.
- [`push`](push.md), [`mov`](mov.md), [`sub`](sub.md) -- the steps the entry lists for nesting
  level 0: push the frame pointer, copy the stack pointer into it, subtract the size.
- [`call`](call.md) -- enters the procedure.
