# `stmxcsr` -- **St**ore **MXCSR** Register State

[STMXCSR -- Store MXCSR Register State](sdm/stmxcsr.md)

## Opcodes

| Opcode        | Instruction   | CPUID | Description                              |
| ------------- | ------------- | ----- | ---------------------------------------- |
| `NP 0F AE /3` | `STMXCSR m32` | SSE   | Store contents of MXCSR register to m32. |

## Related

- [`vstmxcsr`](vstmxcsr.md) -- the VEX form.
- [`ldmxcsr`](ldmxcsr.md) -- loads MXCSR from memory.
- [`fxsave`](fxsave.md) -- saves MXCSR along with the x87, MMX and XMM state.
