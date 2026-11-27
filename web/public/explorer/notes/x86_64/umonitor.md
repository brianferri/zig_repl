# `umonitor` -- **U**ser Level Set Up **Monitor** Address

[UMONITOR -- User Level Set Up Monitor Address](sdm/umonitor.md)

## Opcodes

| Opcode        | Instruction            | CPUID   | Description                                                                                                                                                                                  |
| ------------- | ---------------------- | ------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F AE /6` | `UMONITOR r16/r32/r64` | WAITPKG | Sets up a linear address range to be monitored by hardware and activates the monitor. The address range should be a write-back memory caching type. The address is contained in r16/r32/r64. |

> The Mod field of the ModR/M byte must have value 11B.

The SDM puts that footnote on the entry's operand encoding table.

## Related

- [`umwait`](umwait.md) -- waits for a store to the address range armed here.
