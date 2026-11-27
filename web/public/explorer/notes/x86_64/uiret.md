# `uiret` -- **U**ser-**I**nterrupt **Ret**urn

[UIRET -- User-Interrupt Return](sdm/uiret.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                            |
| ------------- | ----------- | ----- | -------------------------------------- |
| `F3 0F 01 EC` | `UIRET`     | UINTR | Return from handling a user interrupt. |

## Related

- [`iret`](iret.md) -- the interrupt return, which the SDM says UIRET is recorded like in LBRs
  and Intel PT.
- [`stui`](stui.md), [`clui`](clui.md), [`testui`](testui.md) -- set, clear and read the user
  interrupt flag.
- [`senduipi`](senduipi.md) -- sends a user interprocessor interrupt.
