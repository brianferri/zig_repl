# `clwb` -- **C**ache **L**ine **W**rite **B**ack

[CLWB -- Cache Line Write Back](sdm/clwb.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                                                                                                      |
| ------------- | ----------- | ----- | ---------------------------------------------------------------------------------------------------------------- |
| `66 0F AE /6` | `CLWB m8`   | CLWB  | Writes back modified cache line containing m8, and may retain the line in cache hierarchy in non-modified state. |

## Related

- [`clflush`](clflush.md), [`clflushopt`](clflushopt.md) -- write the line back and invalidate it.
- [`cldemote`](cldemote.md) -- moves the line to a more distant cache.
- [`sfence`](sfence.md) -- orders a CLWB against other flushes, as the entry says.
