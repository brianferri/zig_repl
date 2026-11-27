# `endbr32` -- Terminate an Indirect **Br**anch in **32**-bit and Compatibility Mode

[ENDBR32 -- Terminate an Indirect Branch in 32-bit and Compatibility Mode](sdm/endbr32.md)

## Opcodes

| Opcode        | Instruction | CPUID   | Description                                                 |
| ------------- | ----------- | ------- | ----------------------------------------------------------- |
| `F3 0F 1E FB` | `ENDBR32`   | CET_IBT | Terminate indirect branch in 32-bit and compatibility mode. |

The entry's title says Terminate and doesn't spell out the END.

## Related

- [`endbr64`](endbr64.md) -- the form for 64-bit mode.
- [`jmp`](jmp.md), [`call`](call.md) -- the indirect branches it terminates.
