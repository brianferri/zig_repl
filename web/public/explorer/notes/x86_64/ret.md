# `ret` -- **Ret**urn From Procedure

[RET -- Return From Procedure](sdm/ret.md)

## Opcodes

| Opcode  | Instruction | Description                                                      |
| ------- | ----------- | ---------------------------------------------------------------- |
| `C3`    | `RET`       | Near return to calling procedure.                                |
| `CB`    | `RET`       | Far return to calling procedure.                                 |
| `C2 iw` | `RET imm16` | Near return to calling procedure and pop imm16 bytes from stack. |
| `CA iw` | `RET imm16` | Far return to calling procedure and pop imm16 bytes from stack.  |

A near return pops the return instruction pointer from the top of the stack and continues there,
in the same code segment. A far return also pops a segment selector into CS. The `imm16` forms
then release that many more bytes of the stack, such as parameters passed to the procedure.

For a near `ret` at address 0x2010 with the return address 0x1005 on top of the stack, higher
addresses on top and each address counted from `rsp` before the return:

```
address    before ret                 after ret
rsp + 8    caller's data              caller's data       <- rsp
rsp        0x1005           <- rsp    0x1005

rip        0x2010                     0x1005
```

RET pops 0x1005 into `rip`, so execution continues at the instruction after the CALL, and `rsp`
moves up 8 bytes.

## Related

- [`call`](call.md) -- pushes the return address that RET pops.
- [`lret`](lret.md) -- the far return.
- [`iretq`](iretq.md) -- returns from an interrupt.
- [`sysret`](sysret.md) -- returns from a fast system call.
