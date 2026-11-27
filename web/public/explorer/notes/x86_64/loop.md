# `loop` -- **Loop** According to ECX Counter

[LOOP/LOOPcc -- Loop According to ECX Counter](sdm/loop.md)

## Opcodes

| Opcode  | Instruction | Description                                |
| ------- | ----------- | ------------------------------------------ |
| `E2 cb` | `LOOP rel8` | Decrement count; jump short if count != 0. |

## Related

- [`loope`](loope.md), [`loopne`](loopne.md) -- also end the loop on ZF.
- [`jrcxz`](jrcxz.md) -- skips the loop when the count starts at 0.
- [`dec`](dec.md), [`jnz`](jnz.md) -- the decrement and the jump as separate instructions.
