# `rdsspq` -- **R**ea**d** **S**hadow **S**tack **P**ointer, **Q**uadword

[RDSSPD/RDSSPQ -- Read Shadow Stack Pointer](sdm/rdsspd.md)

## Opcodes

| Opcode                       | Instruction  | CPUID  | Description                               |
| ---------------------------- | ------------ | ------ | ----------------------------------------- |
| `F3 REX.W 0F 1E /1 (mod=11)` | `RDSSPQ r64` | CET_SS | Copies shadow stack pointer (SSP) to r64. |

The SDM's title doesn't spell out the Q; this form copies all 64 bits, a quadword.

## Related

- [`rdsspd`](rdsspd.md) -- copies the low 32 bits.
- [`incsspq`](incsspq.md) -- increments the shadow stack pointer.
- [`wrssq`](wrssq.md) -- writes a quadword to the shadow stack.
