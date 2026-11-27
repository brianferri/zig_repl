# `cldemote` -- **C**ache **L**ine **Demote**

[CLDEMOTE -- Cache Line Demote](sdm/cldemote.md)

## Opcodes

| Opcode        | Instruction   | CPUID    | Description                                                                                                                |
| ------------- | ------------- | -------- | -------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 1C /0` | `CLDEMOTE m8` | CLDEMOTE | Hint to hardware to move the cache line containing m8 to a more distant level of the cache without writing back to memory. |

## Related

- [`clwb`](clwb.md) -- writes a modified line back to memory.
- [`clflush`](clflush.md), [`clflushopt`](clflushopt.md) -- write back and invalidate a line.
- [`prefetcht0`](prefetcht0.md) -- prefetches data into the caches.
