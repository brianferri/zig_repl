# `stui` -- **S**e**t** **U**ser **I**nterrupt Flag

[STUI -- Set User Interrupt Flag](sdm/stui.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description              |
| ------------- | ----------- | ----- | ------------------------ |
| `F3 0F 01 EF` | `STUI`      | UINTR | Set user interrupt flag. |

## Related

- [`clui`](clui.md) -- clears the user interrupt flag.
- [`testui`](testui.md) -- copies the user interrupt flag into CF.
- [`sti`](sti.md) -- sets the interrupt flag, taking effect after the next instruction.
