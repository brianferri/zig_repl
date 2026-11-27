# `fxrstor64` -- **R**e**stor**e x87 FPU, MMX, XMM, and MXCSR State, **64**-Bit Mode Format

[FXRSTOR -- Restore x87 FPU, MMX, XMM, and MXCSR State](sdm/fxrstor.md)

## Opcodes

| Opcode                | Instruction          | Description                                                            |
| --------------------- | -------------------- | ---------------------------------------------------------------------- |
| `NP REX.W + 0F AE /1` | `FXRSTOR64 m512byte` | Restore the x87 FPU, MMX, XMM, and MXCSR register state from m512byte. |

The `64` names the third layout the entry describes, "the third format is for 64-bit mode with
FXSAVE64/FXRSTOR64". The SDM doesn't spell out the `fx`.

## Related

- [`fxsave64`](fxsave64.md) -- writes the image this reloads.
- [`fxrstor`](fxrstor.md) -- reloads the image written by `fxsave`.
