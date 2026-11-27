# `sha256msg2` -- **SHA256** **M**e**s**sa**g**e Scheduling, Step **2**

[SHA256MSG2 -- Perform a Final Calculation for the Next Four SHA256 Message
Dwords](sdm/sha256msg2.md)

## Opcodes

| Opcode           | Instruction                  | CPUID | Description                                                                                                                                               |
| ---------------- | ---------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 38 CD /r` | `SHA256MSG2 xmm1, xmm2/m128` | SHA   | Performs the final calculation for the next four SHA256 message dwords using previous message dwords from xmm1 and xmm2/m128, storing the result in xmm1. |

The entry calls it "one of two SHA2 message scheduling instructions": this one performs the final
calculation, after the intermediate one of [`sha256msg1`](sha256msg1.md).

## Related

- [`sha256msg1`](sha256msg1.md) -- the intermediate message calculation.
- [`sha256rnds2`](sha256rnds2.md) -- performs two rounds with the scheduled dwords.
- [`sha1msg2`](sha1msg2.md) -- the SHA1 counterpart.
