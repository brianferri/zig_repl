# `prefetcht0` -- **Prefetch** Data Into Caches Using **T0** Hint

[PREFETCHh -- Prefetch Data Into Caches](sdm/prefetchh.md)

## Opcodes

| Opcode     | Instruction     | Description                                              |
| ---------- | --------------- | -------------------------------------------------------- |
| `0F 18 /1` | `PREFETCHT0 m8` | Move data from m8 closer to the processor using T0 hint. |

The entry spells the hint out as "T0 (temporal data)".

## Related

- [`prefetcht1`](prefetcht1.md), [`prefetcht2`](prefetcht2.md) -- prefetch with the T1 or T2
  hint.
- [`prefetchnta`](prefetchnta.md) -- prefetches with the non-temporal hint.
- [`prefetchit0`](prefetchit0.md) -- prefetches code with the IT0 hint.
- [`prefetchw`](prefetchw.md) -- prefetches in anticipation of a write.
