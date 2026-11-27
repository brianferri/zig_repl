# `umwait` -- **U**ser Level **M**onitor **Wait**

[UMWAIT -- User Level Monitor Wait](sdm/umwait.md)

## Opcodes

| Opcode        | Instruction                | CPUID   | Description                                                                                                                                                 |
| ------------- | -------------------------- | ------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `F2 0F AE /6` | `UMWAIT r32, <edx>, <eax>` | WAITPKG | A hint that allows the processor to stop instruction execution and enter an implementation-dependent optimized state until occurrence of a class of events. |

> The Mod field of the ModR/M byte must have value 11B.

The SDM puts that footnote on the entry's operand encoding table.

## Related

- [`umonitor`](umonitor.md) -- arms the address range this instruction waits on.
- [`tpause`](tpause.md) -- waits only for the time-stamp counter deadline.
