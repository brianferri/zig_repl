# `fxsave64` -- **Save** x87 FPU, MMX Technology, and SSE State, **64**-Bit Mode Format

[FXSAVE -- Save x87 FPU, MMX Technology, and SSE State](sdm/fxsave.md)

## Opcodes

| Opcode                | Instruction         | Description                                                       |
| --------------------- | ------------------- | ----------------------------------------------------------------- |
| `NP REX.W + 0F AE /0` | `FXSAVE64 m512byte` | Save the x87 FPU, MMX, XMM, and MXCSR register state to m512byte. |

The `64` names the layout the FXRSTOR entry describes as "the third format is for 64-bit mode
with FXSAVE64/FXRSTOR64". The SDM doesn't spell out the `fx`.

## Related

- [`fxrstor64`](fxrstor64.md) -- reloads the image this writes.
- [`fxsave`](fxsave.md) -- writes the image read by `fxrstor`.
