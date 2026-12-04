# `jcxz` -- **J**ump if **CX** Register Is 0

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode  | Instruction | Description                     |
| ------- | ----------- | ------------------------------- |
| `E3 cb` | `JCXZ rel8` | Jump short if CX register is 0. |

The SDM writes "is 0" and doesn't spell out the Z. The entry says JCXZ, JECXZ and JRCXZ check
RCX, ECX or CX for 0, the register chosen by the address-size attribute, and that they prevent a
loop ending in a LOOP instruction from running when the count is 0. The SDM marks JCXZ not
encodable in 64-bit mode.

## Related

- [`jecxz`](jecxz.md), [`jrcxz`](jrcxz.md) -- the same opcode, `E3`, testing ECX or RCX.
- [`loop`](loop.md) -- decrements the count and jumps while it isn't 0.
