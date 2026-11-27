# `sha256msg1` -- **SHA256** **M**e**s**sa**g**e Scheduling, Step **1**

[SHA256MSG1 -- Perform an Intermediate Calculation for the Next Four SHA256 Message
Dwords](sdm/sha256msg1.md)

## Opcodes

| Opcode           | Instruction                  | CPUID | Description                                                                                                                                                     |
| ---------------- | ---------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 38 CC /r` | `SHA256MSG1 xmm1, xmm2/m128` | SHA   | Performs an intermediate calculation for the next four SHA256 message dwords using previous message dwords from xmm1 and xmm2/m128, storing the result in xmm1. |

The entry calls it "one of two SHA256 message scheduling instructions": this one performs the
intermediate calculation, [`sha256msg2`](sha256msg2.md) the final one.

## Related

- [`sha256msg2`](sha256msg2.md) -- the final message calculation.
- [`sha256rnds2`](sha256rnds2.md) -- performs two rounds with the scheduled dwords.
- [`sha1msg1`](sha1msg1.md) -- the SHA1 counterpart.
