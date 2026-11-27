# `endbr64` -- Terminate an Indirect **Br**anch in **64**-bit Mode

[ENDBR64 -- Terminate an Indirect Branch in 64-bit Mode](sdm/endbr64.md)

## Opcodes

| Opcode        | Instruction | CPUID   | Description                               |
| ------------- | ----------- | ------- | ----------------------------------------- |
| `F3 0F 1E FA` | `ENDBR64`   | CET_IBT | Terminate indirect branch in 64-bit mode. |

The entry's title says Terminate and doesn't spell out the END.

## Related

- [`endbr32`](endbr32.md) -- the form for 32-bit and compatibility mode.
- [`jmp`](jmp.md), [`call`](call.md) -- the indirect branches it terminates.
