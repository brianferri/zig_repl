# `senduipi` -- **Send** **U**ser **I**nter**p**rocessor **I**nterrupt

[SENDUIPI -- Send User Interprocessor Interrupt](sdm/senduipi.md)

## Opcodes

| Opcode        | Instruction    | CPUID | Description                         |
| ------------- | -------------- | ----- | ----------------------------------- |
| `F3 0F C7 /6` | `SENDUIPI reg` | UINTR | Send interprocessor user interrupt. |

## Related

- [`uiret`](uiret.md) -- returns from a user-interrupt handler.
- [`stui`](stui.md), [`clui`](clui.md) -- set and clear the user interrupt flag.
- [`testui`](testui.md) -- copies the user interrupt flag into CF.
