# `iretd` -- **I**nterrupt **Ret**urn **D**ouble

[IRET/IRETD/IRETQ -- Interrupt Return](sdm/iret.md)

## Opcodes

| Opcode | Instruction | Description                             |
| ------ | ----------- | --------------------------------------- |
| `CF`   | `IRETD`     | Interrupt return (32-bit operand size). |

The entry calls IRETD "interrupt return double", "intended for use when returning from an
interrupt when using the 32-bit operand size".

## Related

- [`iret`](iret.md) -- the same opcode.
- [`iretq`](iretq.md), [`iretw`](iretw.md) -- the 64-bit and 16-bit forms.
- [`int`](int.md) -- calls the handler IRETD returns from.
