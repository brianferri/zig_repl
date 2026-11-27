# `clrssbsy` -- **Cl**ea**r** **S**hadow **S**tack **B**u**sy** Flag

[CLRSSBSY -- Clear Busy Flag in a Supervisor Shadow Stack Token](sdm/clrssbsy.md)

## Opcodes

| Opcode        | Instruction    | CPUID  | Description                                                        |
| ------------- | -------------- | ------ | ------------------------------------------------------------------ |
| `F3 0F AE /6` | `CLRSSBSY m64` | CET_SS | Clear busy flag in supervisor shadow stack token reference by m64. |

The entry's title is "Clear Busy Flag in a Supervisor Shadow Stack Token"; the heading puts the
words in the mnemonic's order.

## Related

- [`incsspd`](incsspd.md), [`incsspq`](incsspq.md) -- move the shadow stack pointer.
- [`rdsspd`](rdsspd.md), [`rdsspq`](rdsspq.md) -- read the shadow stack pointer.
