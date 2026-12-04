# `clflush` -- **C**ache **L**ine, **Flush**

[CLFLUSH -- Flush Cache Line](sdm/clflush.md)

## Opcodes

| Opcode        | Instruction  | Description                       |
| ------------- | ------------ | --------------------------------- |
| `NP 0F AE /7` | `CLFLUSH m8` | Flushes cache line containing m8. |

The entry's title is "Flush Cache Line"; the heading puts the words in the mnemonic's order.

## Related

- [`clflushopt`](clflushopt.md) -- the same flush, unordered against other flushes.
- [`clwb`](clwb.md) -- writes the line back and may leave it in the cache.
- [`cldemote`](cldemote.md) -- moves the line to a more distant cache.
- [`sfence`](sfence.md) -- orders a CLFLUSH against CLFLUSHOPT and CLWB, as the entry says.
