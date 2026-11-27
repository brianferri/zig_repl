# `verw` -- **Ver**ify a Segment for **W**riting

[VERR/VERW -- Verify a Segment for Reading or Writing](sdm/verr.md)

## Opcodes

| Opcode     | Instruction  | Description                                              |
| ---------- | ------------ | -------------------------------------------------------- |
| `0F 00 /5` | `VERW r/m16` | Set ZF=1 if segment specified with r/m16 can be written. |

## Related

- [`verr`](verr.md) -- verifies the segment for reading.
