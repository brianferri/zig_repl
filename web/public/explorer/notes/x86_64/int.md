# `int` -- Call to **Int**errupt Procedure

[INT n/INTO/INT3/INT1 -- Call to Interrupt Procedure](sdm/int.md)

## Opcodes

| Opcode  | Instruction | Description                                                          |
| ------- | ----------- | -------------------------------------------------------------------- |
| `CD ib` | `INT imm8`  | Generate software interrupt with vector specified by immediate byte. |

The entry compares it to a far CALL that also pushes EFLAGS before the return address; the handler
returns with IRET.

## Related

- [`int3`](int3.md), [`int1`](int1.md), [`into`](into.md) -- one-byte forms for the breakpoint,
  debug and overflow exceptions.
- [`iret`](iret.md) -- returns from the handler.
- [`syscall`](syscall.md) -- makes a fast system call.
