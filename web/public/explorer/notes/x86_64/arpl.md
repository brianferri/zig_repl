# `arpl` -- **A**djust **RPL** Field of Segment Selector

[ARPL -- Adjust RPL Field of Segment Selector](sdm/arpl.md)

## Opcodes

| Opcode  | Instruction       | Description                                      |
| ------- | ----------------- | ------------------------------------------------ |
| `63 /r` | `ARPL r/m16, r16` | Adjust RPL of r/m16 to not less than RPL of r16. |

The SDM marks it not encodable in 64-bit mode.

## Related

- [`lar`](lar.md), [`lsl`](lsl.md) -- read other fields of a segment descriptor.
- [`verr`](verr.md), [`verw`](verw.md) -- check whether a segment can be read or written.
