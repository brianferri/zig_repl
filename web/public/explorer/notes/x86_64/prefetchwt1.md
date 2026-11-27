# `prefetchwt1` -- **Prefetch** Vector Data Into Caches With Intent to **W**rite and **T1** Hint

[PREFETCHWT1 -- Prefetch Vector Data Into Caches With Intent to Write and T1
Hint](sdm/prefetchwt1.md)

## Opcodes

| Opcode     | Instruction      | CPUID       | Description                                                                   |
| ---------- | ---------------- | ----------- | ----------------------------------------------------------------------------- |
| `0F 0D /2` | `PREFETCHWT1 m8` | PREFETCHWT1 | Move data from m8 closer to the processor using T1 hint with intent to write. |

The SDM documents it in Volume 2D, among the instructions unique to Intel Xeon Phi processors.

## Related

- [`prefetchw`](prefetchw.md) -- the same opcode, `0F 0D`, with `/1`: prefetches in anticipation
  of a write.
- [`prefetcht1`](prefetcht1.md) -- prefetches with the T1 hint for reading.
