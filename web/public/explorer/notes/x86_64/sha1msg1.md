# `sha1msg1` -- **SHA1** **M**e**s**sa**g**e Scheduling, Step **1**

[SHA1MSG1 -- Perform an Intermediate Calculation for the Next Four SHA1 Message
Dwords](sdm/sha1msg1.md)

## Opcodes

| Opcode           | Instruction                | CPUID | Description                                                                                                                                                   |
| ---------------- | -------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 38 C9 /r` | `SHA1MSG1 xmm1, xmm2/m128` | SHA   | Performs an intermediate calculation for the next four SHA1 message dwords using previous message dwords from xmm1 and xmm2/m128, storing the result in xmm1. |

The entry calls it "one of two SHA1 message scheduling instructions": this one performs the
intermediate calculation, [`sha1msg2`](sha1msg2.md) the final one.

## Related

- [`sha1msg2`](sha1msg2.md) -- the final message calculation.
- [`sha1rnds4`](sha1rnds4.md) -- performs four rounds with the scheduled dwords.
- [`sha256msg1`](sha256msg1.md) -- the SHA256 counterpart.
