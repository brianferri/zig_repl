# `prefetchnta` -- **Prefetch** Data Into Caches Using **NTA** Hint

[PREFETCHh -- Prefetch Data Into Caches](sdm/prefetchh.md)

## Opcodes

| Opcode     | Instruction      | Description                                               |
| ---------- | ---------------- | --------------------------------------------------------- |
| `0F 18 /0` | `PREFETCHNTA m8` | Move data from m8 closer to the processor using NTA hint. |

The entry spells the hint out as "NTA (non-temporal data with respect to all cache levels)".

## Related

- [`prefetcht0`](prefetcht0.md), [`prefetcht1`](prefetcht1.md), [`prefetcht2`](prefetcht2.md) --
  prefetch with a temporal hint.
