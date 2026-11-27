# `prefetcht2` -- **Prefetch** Data Into Caches Using **T2** Hint

[PREFETCHh -- Prefetch Data Into Caches](sdm/prefetchh.md)

## Opcodes

| Opcode     | Instruction     | Description                                              |
| ---------- | --------------- | -------------------------------------------------------- |
| `0F 18 /3` | `PREFETCHT2 m8` | Move data from m8 closer to the processor using T2 hint. |

The entry spells the hint out as "T2 (temporal data with respect to second level cache misses)".

## Related

- [`prefetcht0`](prefetcht0.md), [`prefetcht1`](prefetcht1.md) -- prefetch with the T0 or T1
  hint.
- [`prefetchnta`](prefetchnta.md) -- prefetches with the non-temporal hint.
