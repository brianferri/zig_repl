# `prefetchit1` -- **Prefetch** Data Into Caches Using **IT1** Hint

[PREFETCHh -- Prefetch Data Into Caches](sdm/prefetchh.md)

## Opcodes

| Opcode     | Instruction      | Description                                                             |
| ---------- | ---------------- | ----------------------------------------------------------------------- |
| `0F 18 /6` | `PREFETCHIT1 m8` | Move code from relative address closer to the processor using IT1 hint. |

The entry spells the hint out as "IT1 (temporal code with respect to first level cache misses)".
The row prefetches code, and the entry says "PREFETCHIT0/1 can be used in 64-bit mode with
RIP-relative addressing; they remain NOPs otherwise."

## Related

- [`prefetchit0`](prefetchit0.md) -- prefetches code with the IT0 hint.
- [`prefetcht1`](prefetcht1.md) -- prefetches data with the T1 hint.
