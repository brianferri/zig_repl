# `call` -- **Call** Procedure

[CALL -- Call Procedure](sdm/call.md)

## Opcodes

| Opcode        | Instruction     | Description                                                                                                                                                                                                                                             |
| ------------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `E8 cw`       | `CALL rel16`    | Call near, relative, displacement relative to next instruction.                                                                                                                                                                                         |
| `E8 cd`       | `CALL rel32`    | Call near, relative, displacement relative to next instruction. 32-bit displacement sign extended to 64-bits in 64-bit mode.                                                                                                                            |
| `FF /2`       | `CALL r/m16`    | Call near, absolute indirect, address given in r/m16.                                                                                                                                                                                                   |
| `FF /2`       | `CALL r/m32`    | Call near, absolute indirect, address given in r/m32.                                                                                                                                                                                                   |
| `FF /2`       | `CALL r/m64`    | Call near, absolute indirect, address given in r/m64.                                                                                                                                                                                                   |
| `9A cd`       | `CALL ptr16:16` | Call far, absolute, address given in operand.                                                                                                                                                                                                           |
| `9A cp`       | `CALL ptr16:32` | Call far, absolute, address given in operand.                                                                                                                                                                                                           |
| `FF /3`       | `CALL m16:16`   | Call far, absolute indirect address given in m16:16. In 32-bit mode: if selector points to a gate, then RIP = 32-bit zero extended displacement taken from gate; else RIP = zero extended 16-bit offset from far pointer referenced in the instruction. |
| `FF /3`       | `CALL m16:32`   | In 64-bit mode: If selector points to a gate, then RIP = 64-bit displacement taken from gate; else RIP = zero extended 32-bit offset from far pointer referenced in the instruction.                                                                    |
| `REX.W FF /3` | `CALL m16:64`   | In 64-bit mode: If selector points to a gate, then RIP = 64-bit displacement taken from gate; else RIP = 64-bit offset from far pointer referenced in the instruction.                                                                                  |

For a near call, the entry says the linking information it pushes is the offset of the
instruction after the CALL, "for use later as a return-instruction pointer", which `ret` pops.

For a 5-byte `call f` at address 0x1000, with `f` at 0x2000, higher addresses on top and each
address counted from `rsp` before the call:

```
address    before call f              after call f
rsp        caller's data    <- rsp    caller's data
rsp - 8                               0x1005              <- rsp

rip        0x1000                     0x2000
```

The return address, 0x1005, is the address of the instruction after the CALL. It goes on the stack
8 bytes below the old top, and `rip` moves to `f`.

## Related

- [`ret`](ret.md) -- returns to the address it pushed.
- [`jmp`](jmp.md) -- transfers control "without recording return information", as its entry says.
- [`lret`](lret.md) -- returns from a far call.
- [`int`](int.md) -- calls an interrupt handler.
