# `incsspq` -- **Inc**rement **S**hadow **S**tack **P**ointer

[INCSSPD/INCSSPQ -- Increment Shadow Stack Pointer](sdm/incsspd.md)

## Opcodes

| Opcode              | Instruction   | CPUID  | Description                    |
| ------------------- | ------------- | ------ | ------------------------------ |
| `F3 REX.W 0F AE /5` | `INCSSPQ r64` | CET_SS | Increment SSP by 8 * r64[7:0]. |

The entry doesn't spell out the final Q; this form takes a 64-bit register and steps by 8 bytes
per element.

## Related

- [`incsspd`](incsspd.md) -- the 32-bit form, stepping by 4.
- [`rdsspq`](rdsspq.md) -- reads the shadow stack pointer.
- [`clrssbsy`](clrssbsy.md) -- clears the busy flag in a supervisor shadow stack token.
