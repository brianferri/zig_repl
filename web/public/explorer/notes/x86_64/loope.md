# `loope` -- **Loop** According to ECX Counter

[LOOP/LOOPcc -- Loop According to ECX Counter](sdm/loop.md)

## Opcodes

| Opcode  | Instruction  | Description                                           |
| ------- | ------------ | ----------------------------------------------------- |
| `E1 cb` | `LOOPE rel8` | Decrement count; jump short if count != 0 and ZF = 1. |

The SDM doesn't spell out the E; the row gives the condition.

## Related

- [`loopne`](loopne.md) -- the opposite ZF condition.
- [`loop`](loop.md) -- tests the count only.
- [`je`](je.md) -- jumps on ZF = 1.
