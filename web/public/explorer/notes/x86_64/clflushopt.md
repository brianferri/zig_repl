# `clflushopt` -- **C**ache **L**ine, **Flush** **Opt**imized

[CLFLUSHOPT -- Flush Cache Line Optimized](sdm/clflushopt.md)

## Opcodes

| Opcode            | Instruction     | Description                       |
| ----------------- | --------------- | --------------------------------- |
| `NFx 66 0F AE /7` | `CLFLUSHOPT m8` | Flushes cache line containing m8. |

The entry's title is "Flush Cache Line Optimized"; the heading puts the words in the mnemonic's
order.

## Related

- [`clflush`](clflush.md) -- the same flush, ordered against writes and other CLFLUSH executions.
- [`clwb`](clwb.md) -- writes the line back and may leave it in the cache.
- [`sfence`](sfence.md) -- orders it against other flushes, as the entry says.
