# `fxrstor` -- **R**e**stor**e x87 FPU, MMX, XMM, and MXCSR State

[FXRSTOR -- Restore x87 FPU, MMX, XMM, and MXCSR State](sdm/fxrstor.md)

## Opcodes

| Opcode        | Instruction        | Description                                                            |
| ------------- | ------------------ | ---------------------------------------------------------------------- |
| `NP 0F AE /1` | `FXRSTOR m512byte` | Restore the x87 FPU, MMX, XMM, and MXCSR register state from m512byte. |

The SDM doesn't spell out the `fx` in `fxrstor`.

## Related

- [`fxsave`](fxsave.md) -- writes the image this reloads.
- [`fxrstor64`](fxrstor64.md) -- reloads the 64-bit mode image written by `fxsave64`.
- [`frstor`](frstor.md) -- reloads the x87 FPU state only.
- [`ldmxcsr`](ldmxcsr.md) -- loads only MXCSR.
