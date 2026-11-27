# `prefetcht1` -- **Prefetch** Data Into Caches Using **T1** Hint

[PREFETCHh -- Prefetch Data Into Caches](sdm/prefetchh.md)

## Opcodes

| Opcode     | Instruction     | Description                                              |
| ---------- | --------------- | -------------------------------------------------------- |
| `0F 18 /2` | `PREFETCHT1 m8` | Move data from m8 closer to the processor using T1 hint. |

The entry spells the hint out as "T1 (temporal data with respect to first level cache misses)".

## Related

- [`prefetcht0`](prefetcht0.md), [`prefetcht2`](prefetcht2.md) -- prefetch with the T0 or T2
  hint.
- [`prefetchnta`](prefetchnta.md) -- prefetches with the non-temporal hint.
- [`prefetchit1`](prefetchit1.md) -- prefetches code with the IT1 hint.
- [`prefetchwt1`](prefetchwt1.md) -- prefetches with the T1 hint and intent to write.
