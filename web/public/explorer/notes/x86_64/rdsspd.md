# `rdsspd` -- **R**ea**d** **S**hadow **S**tack **P**ointer, **D**oubleword

[RDSSPD/RDSSPQ -- Read Shadow Stack Pointer](sdm/rdsspd.md)

## Opcodes

| Opcode                 | Instruction  | CPUID  | Description                                            |
| ---------------------- | ------------ | ------ | ------------------------------------------------------ |
| `F3 0F 1E /1 (mod=11)` | `RDSSPD r32` | CET_SS | Copy low 32 bits of shadow stack pointer (SSP) to r32. |

The SDM's title doesn't spell out the D; this form copies the low 32 bits, a doubleword.

## Related

- [`rdsspq`](rdsspq.md) -- copies all 64 bits.
- [`incsspd`](incsspd.md) -- increments the shadow stack pointer.
- [`wrssd`](wrssd.md) -- writes a doubleword to the shadow stack.
