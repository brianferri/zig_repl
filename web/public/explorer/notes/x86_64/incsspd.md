# `incsspd` -- **Inc**rement **S**hadow **S**tack **P**ointer

[INCSSPD/INCSSPQ -- Increment Shadow Stack Pointer](sdm/incsspd.md)

## Opcodes

| Opcode        | Instruction   | CPUID  | Description                    |
| ------------- | ------------- | ------ | ------------------------------ |
| `F3 0F AE /5` | `INCSSPD r32` | CET_SS | Increment SSP by 4 * r32[7:0]. |

The entry doesn't spell out the final D; this form takes a 32-bit register and steps by 4 bytes
per element.

## Related

- [`incsspq`](incsspq.md) -- the 64-bit form, stepping by 8.
- [`rdsspd`](rdsspd.md) -- reads the shadow stack pointer.
- [`clrssbsy`](clrssbsy.md) -- clears the busy flag in a supervisor shadow stack token.
