# `loopne` -- **Loop** According to ECX Counter

[LOOP/LOOPcc -- Loop According to ECX Counter](sdm/loop.md)

## Opcodes

| Opcode  | Instruction   | Description                                           |
| ------- | ------------- | ----------------------------------------------------- |
| `E0 cb` | `LOOPNE rel8` | Decrement count; jump short if count != 0 and ZF = 0. |

The SDM doesn't spell out the NE; the row gives the condition.

## Related

- [`loope`](loope.md) -- the opposite ZF condition.
- [`loop`](loop.md) -- tests the count only.
- [`jne`](jne.md) -- jumps on ZF = 0.
