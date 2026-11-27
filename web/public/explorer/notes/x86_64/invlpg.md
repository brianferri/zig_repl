# `invlpg` -- **Inv**alidate TLB Entries

[INVLPG -- Invalidate TLB Entries](sdm/invlpg.md)

## Opcodes

| Opcode    | Instruction | Description                                   |
| --------- | ----------- | --------------------------------------------- |
| `0F 01/7` | `INVLPG m`  | Invalidate TLB entries for page containing m. |

> See the IA-32 Architecture Compatibility section below.

The opcode carries that note in the SDM; the section says the instruction is implementation
dependent and isn't supported before the Intel486. The SDM doesn't spell out the LPG; the entry
says it flushes the TLB entries for the page that contains the operand's address.

## Related

- [`invpcid`](invpcid.md) -- invalidates by process-context identifier.
- [`invd`](invd.md) -- invalidates the internal caches.
