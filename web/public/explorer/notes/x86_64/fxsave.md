# `fxsave` -- **Save** x87 FPU, MMX Technology, and SSE State

[FXSAVE -- Save x87 FPU, MMX Technology, and SSE State](sdm/fxsave.md)

## Opcodes

| Opcode        | Instruction       | Description                                                       |
| ------------- | ----------------- | ----------------------------------------------------------------- |
| `NP 0F AE /0` | `FXSAVE m512byte` | Save the x87 FPU, MMX, XMM, and MXCSR register state to m512byte. |

The SDM doesn't spell out the `fx` in `fxsave`.

## Related

- [`fxrstor`](fxrstor.md) -- reloads the image this writes.
- [`fxsave64`](fxsave64.md) -- writes the 64-bit mode image.
- [`fsave`](fsave.md) -- saves the x87 FPU state only.
- [`stmxcsr`](stmxcsr.md) -- stores only MXCSR.
