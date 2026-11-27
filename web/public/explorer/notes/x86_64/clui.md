# `clui` -- **Cl**ear **U**ser **I**nterrupt Flag

[CLUI -- Clear User Interrupt Flag](sdm/clui.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                                                                          |
| ------------- | ----------- | ----- | ------------------------------------------------------------------------------------ |
| `F3 0F 01 EE` | `CLUI`      | UINTR | Clear user interrupt flag; user interrupts blocked when user interrupt flag cleared. |

## Related

- [`stui`](stui.md) -- sets the user interrupt flag.
- [`testui`](testui.md) -- copies the user interrupt flag into CF.
- [`cli`](cli.md) -- clears the interrupt flag.
