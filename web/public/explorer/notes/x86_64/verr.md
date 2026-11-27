# `verr` -- **Ver**ify a Segment for **R**eading

[VERR/VERW -- Verify a Segment for Reading or Writing](sdm/verr.md)

## Opcodes

| Opcode     | Instruction  | Description                                           |
| ---------- | ------------ | ----------------------------------------------------- |
| `0F 00 /4` | `VERR r/m16` | Set ZF=1 if segment specified with r/m16 can be read. |

## Related

- [`verw`](verw.md) -- verifies the segment for writing.
