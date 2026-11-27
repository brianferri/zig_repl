# `prefetchw` -- **Prefetch** Data Into Caches in Anticipation of a **W**rite

[PREFETCHW -- Prefetch Data Into Caches in Anticipation of a Write](sdm/prefetchw.md)

## Opcodes

| Opcode     | Instruction    | CPUID     | Description                                                           |
| ---------- | -------------- | --------- | --------------------------------------------------------------------- |
| `0F 0D /1` | `PREFETCHW m8` | PREFETCHW | Move data from m8 closer to the processor in anticipation of a write. |

## Related

- [`prefetchwt1`](prefetchwt1.md) -- prefetches with intent to write and the T1 hint.
- [`prefetcht0`](prefetcht0.md) -- prefetches for reading.
