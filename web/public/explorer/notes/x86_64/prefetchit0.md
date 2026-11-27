# `prefetchit0` -- **Prefetch** Data Into Caches Using **IT0** Hint

[PREFETCHh -- Prefetch Data Into Caches](sdm/prefetchh.md)

## Opcodes

| Opcode     | Instruction      | Description                                                             |
| ---------- | ---------------- | ----------------------------------------------------------------------- |
| `0F 18 /7` | `PREFETCHIT0 m8` | Move code from relative address closer to the processor using IT0 hint. |

The entry spells the hint out as "IT0 (temporal code)". The row prefetches code, and the entry
says "PREFETCHIT0/1 can be used in 64-bit mode with RIP-relative addressing; they remain NOPs
otherwise."

## Related

- [`prefetchit1`](prefetchit1.md) -- prefetches code with the IT1 hint.
- [`prefetcht0`](prefetcht0.md) -- prefetches data with the T0 hint.
