# `pop` -- **Pop** a Value From the Stack

[POP -- Pop a Value From the Stack](sdm/pop.md)

## Opcodes

| Opcode   | Instruction | Description                                                                            |
| -------- | ----------- | -------------------------------------------------------------------------------------- |
| `8F /0`  | `POP r/m16` | Pop top of stack into m16; increment stack pointer.                                    |
| `8F /0`  | `POP r/m32` | Pop top of stack into m32; increment stack pointer.                                    |
| `8F /0`  | `POP r/m64` | Pop top of stack into m64; increment stack pointer. Cannot encode 32-bit operand size. |
| `58+ rw` | `POP r16`   | Pop top of stack into r16; increment stack pointer.                                    |
| `58+ rd` | `POP r32`   | Pop top of stack into r32; increment stack pointer.                                    |
| `58+ rd` | `POP r64`   | Pop top of stack into r64; increment stack pointer. Cannot encode 32-bit operand size. |
| `1F`     | `POP DS`    | Pop top of stack into DS; increment stack pointer.                                     |
| `07`     | `POP ES`    | Pop top of stack into ES; increment stack pointer.                                     |
| `17`     | `POP SS`    | Pop top of stack into SS; increment stack pointer.                                     |
| `0F A1`  | `POP FS`    | Pop top of stack into FS; increment stack pointer by 16 bits.                          |
| `0F A1`  | `POP FS`    | Pop top of stack into FS; increment stack pointer by 32 bits.                          |
| `0F A1`  | `POP FS`    | Pop top of stack into FS; increment stack pointer by 64 bits.                          |
| `0F A9`  | `POP GS`    | Pop top of stack into GS; increment stack pointer by 16 bits.                          |
| `0F A9`  | `POP GS`    | Pop top of stack into GS; increment stack pointer by 32 bits.                          |
| `0F A9`  | `POP GS`    | Pop top of stack into GS; increment stack pointer by 64 bits.                          |

Popping increments the stack pointer by 2, 4 or 8, as the operand size says.

For the `pop rbp` a function ends with, right before its `ret`, higher addresses on top and each
address counted from `rsp` before the pop:

```
address    before pop rbp             after pop rbp
rsp + 8    return address             return address      <- rsp
rsp        rbp's old value  <- rsp    rbp's old value
```

`rbp` receives the value on top and `rsp` moves up 8 bytes to the return address. The popped bytes
stay in memory, below the new top.

## Related

- [`push`](push.md) -- the reverse: decrements the stack pointer and stores.
- [`popfq`](popfq.md) -- pops into RFLAGS.
- [`ret`](ret.md) -- pops the return address and jumps to it.
- [`leave`](leave.md) -- sets RSP to RBP, then pops RBP.
