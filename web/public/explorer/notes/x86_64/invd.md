# `invd` -- **Inv**alidate Internal Caches

[INVD -- Invalidate Internal Caches](sdm/invd.md)

## Opcodes

| Opcode  | Instruction | Description                                                  |
| ------- | ----------- | ------------------------------------------------------------ |
| `0F 08` | `INVD`      | Flush internal caches; initiate flushing of external caches. |

> See the IA-32 Architecture Compatibility section below.

The opcode carries that note in the SDM; the section says the instruction is implementation
dependent and isn't supported before the Intel486. The SDM doesn't spell out the D. The entry
recommends WBINVD unless discarding modified lines is the point.

## Related

- [`invlpg`](invlpg.md) -- invalidates TLB entries for a page.
- [`clflush`](clflush.md) -- writes back and invalidates one cache line.
