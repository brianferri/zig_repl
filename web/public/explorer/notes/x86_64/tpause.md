# `tpause` -- **T**imed **PAUSE**

[TPAUSE -- Timed PAUSE](sdm/tpause.md)

## Opcodes

| Opcode        | Instruction                | CPUID   | Description                                                                                                            |
| ------------- | -------------------------- | ------- | ---------------------------------------------------------------------------------------------------------------------- |
| `66 0F AE /6` | `TPAUSE r32, <edx>, <eax>` | WAITPKG | Directs the processor to enter an implementation-dependent optimized state until the TSC reaches the value in EDX:EAX. |

> The Mod field of the ModR/M byte must have value 11B.

The SDM puts that footnote on the entry's operand encoding table.

## Related

- [`pause`](pause.md) -- the spin loop hint, untimed.
- [`umwait`](umwait.md) -- waits the same way, also until a store to a monitored address.
