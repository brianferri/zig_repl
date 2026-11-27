# `iretq` -- **I**nterrupt **Ret**urn (64-bit operand size)

[IRET/IRETD/IRETQ -- Interrupt Return](sdm/iret.md)

## Opcodes

| Opcode       | Instruction | Description                             |
| ------------ | ----------- | --------------------------------------- |
| `REX.W + CF` | `IRETQ`     | Interrupt return (64-bit operand size). |

The SDM doesn't spell out the Q; the entry says the REX.W prefix "promotes operation to 64 bits
(IRETQ)".

## Related

- [`iret`](iret.md), [`iretd`](iretd.md), [`iretw`](iretw.md) -- the other operand sizes.
- [`sysret`](sysret.md) -- returns from a fast system call.
- [`int`](int.md) -- calls the handler IRETQ returns from.
