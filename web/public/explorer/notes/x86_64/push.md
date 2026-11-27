# `push` -- **Push** Word, Doubleword, or Quadword Onto the Stack

[PUSH -- Push Word, Doubleword, or Quadword Onto the Stack](sdm/push.md)

## Opcodes

| Opcode  | Instruction  | Description |
| ------- | ------------ | ----------- |
| `FF /6` | `PUSH r/m16` | Push r/m16. |
| `FF /6` | `PUSH r/m32` | Push r/m32. |
| `FF /6` | `PUSH r/m64` | Push r/m64. |
| `50+rw` | `PUSH r16`   | Push r16.   |
| `50+rd` | `PUSH r32`   | Push r32.   |
| `50+rd` | `PUSH r64`   | Push r64.   |
| `6A ib` | `PUSH imm8`  | Push imm8.  |
| `68 iw` | `PUSH imm16` | Push imm16. |
| `68 id` | `PUSH imm32` | Push imm32. |
| `0E`    | `PUSH CS`    | Push CS.    |
| `16`    | `PUSH SS`    | Push SS.    |
| `1E`    | `PUSH DS`    | Push DS.    |
| `06`    | `PUSH ES`    | Push ES.    |
| `0F A0` | `PUSH FS`    | Push FS.    |
| `0F A8` | `PUSH GS`    | Push GS.    |

> See the IA-32 Architecture Compatibility section below.

The SDM puts that note on the Opcode column of its table. The section it points to says which
value `PUSH ESP` pushes on older processors.

Pushing decrements the stack pointer by 2, 4 or 8, as the operand size says; an immediate smaller
than the operand size is sign-extended. For the `push rbp` a function starts with, right after the
`call` that pushed its return address, higher addresses on top and each address counted from
`rsp` before the push:

```
address    before push rbp            after push rbp
rsp + 8    the caller's stack         the caller's stack
rsp        return address   <- rsp    return address
rsp - 8                               rbp's value         <- rsp
```

The stack grows down: the new value sits 8 bytes below the old top, and `rsp` points at it.

## Related

- [`pop`](pop.md) -- the reverse: loads and increments the stack pointer.
- [`pushfq`](pushfq.md) -- pushes RFLAGS.
- [`call`](call.md) -- pushes the return address and jumps.
