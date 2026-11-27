# `ldmxcsr` -- **L**oa**d** **MXCSR** Register

[LDMXCSR -- Load MXCSR Register](sdm/ldmxcsr.md)

## Opcodes

| Opcode        | Instruction   | CPUID | Description                   |
| ------------- | ------------- | ----- | ----------------------------- |
| `NP 0F AE /2` | `LDMXCSR m32` | SSE   | Load MXCSR register from m32. |

## Related

- [`vldmxcsr`](vldmxcsr.md) -- the VEX form.
- [`stmxcsr`](stmxcsr.md) -- stores MXCSR to memory.
- [`fxrstor`](fxrstor.md) -- reloads MXCSR along with the x87, MMX and XMM state.
