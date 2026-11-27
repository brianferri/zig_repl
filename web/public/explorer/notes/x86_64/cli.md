# `cli` -- **Cl**ear **I**nterrupt Flag

[CLI -- Clear Interrupt Flag](sdm/cli.md)

## Opcodes

| Opcode | Instruction | Description                                                            |
| ------ | ----------- | ---------------------------------------------------------------------- |
| `FA`   | `CLI`       | Clear interrupt flag; interrupts disabled when interrupt flag cleared. |

## Related

- [`sti`](sti.md) -- sets the interrupt flag.
- [`clui`](clui.md) -- clears the user interrupt flag.
- [`hlt`](hlt.md) -- halts until an interrupt.
