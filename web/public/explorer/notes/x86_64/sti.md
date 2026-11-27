# `sti` -- **S**e**t** **I**nterrupt Flag

[STI -- Set Interrupt Flag](sdm/sti.md)

## Opcodes

| Opcode | Instruction | Description                                                                                   |
| ------ | ----------- | --------------------------------------------------------------------------------------------- |
| `FB`   | `STI`       | Set interrupt flag; external, maskable interrupts enabled at the end of the next instruction. |

## Related

- [`cli`](cli.md) -- clears the interrupt flag.
- [`stui`](stui.md) -- sets the user interrupt flag, taking effect immediately.
