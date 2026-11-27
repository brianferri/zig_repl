# `jecxz` -- **J**ump if **ECX** Register Is 0

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode  | Instruction  | Description                      |
| ------- | ------------ | -------------------------------- |
| `E3 cb` | `JECXZ rel8` | Jump short if ECX register is 0. |

The SDM writes "is 0" and doesn't spell out the Z. The entry says JCXZ, JECXZ and JRCXZ check
RCX, ECX or CX for 0, the register chosen by the address-size attribute.

## Related

- [`jcxz`](jcxz.md), [`jrcxz`](jrcxz.md) -- the same opcode, `E3`, testing CX or RCX.
- [`loop`](loop.md) -- decrements the count and jumps while it isn't 0.
