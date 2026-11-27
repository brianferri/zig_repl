# `invpcid` -- **Inv**alidate **P**rocess-**C**ontext **Id**entifier

[INVPCID -- Invalidate Process-Context Identifier](sdm/invpcid.md)

## Opcodes

| Opcode           | Instruction         | CPUID   | Description                                                                                                           |
| ---------------- | ------------------- | ------- | --------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 82 /r` | `INVPCID r32, m128` | INVPCID | Invalidates entries in the TLBs and paging-structure caches based on invalidation type in r32 and descriptor in m128. |
| `66 0F 38 82 /r` | `INVPCID r64, m128` | INVPCID | Invalidates entries in the TLBs and paging-structure caches based on invalidation type in r64 and descriptor in m128. |

## Related

- [`invlpg`](invlpg.md) -- invalidates the TLB entries for one page.
