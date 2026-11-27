# `testui` -- Determine **U**ser **I**nterrupt Flag

[TESTUI -- Determine User Interrupt Flag](sdm/testui.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                                     |
| ------------- | ----------- | ----- | ----------------------------------------------- |
| `F3 0F 01 ED` | `TESTUI`    | UINTR | Copies the current value of UIF into EFLAGS.CF. |

The SDM names it Determine User Interrupt Flag and doesn't spell out the "test" in the mnemonic.

## Related

- [`stui`](stui.md) -- sets the user interrupt flag.
- [`clui`](clui.md) -- clears the user interrupt flag.
- [`uiret`](uiret.md) -- returns from handling a user interrupt.
