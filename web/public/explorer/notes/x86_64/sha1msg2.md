# `sha1msg2` -- **SHA1** **M**e**s**sa**g**e Scheduling, Step **2**

[SHA1MSG2 -- Perform a Final Calculation for the Next Four SHA1 Message Dwords](sdm/sha1msg2.md)

## Opcodes

| Opcode           | Instruction                | CPUID | Description                                                                                                                                                                           |
| ---------------- | -------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 38 CA /r` | `SHA1MSG2 xmm1, xmm2/m128` | SHA   | Performs the final calculation for the next four SHA1 message dwords using intermediate results from xmm1 and the previous message dwords from xmm2/m128, storing the result in xmm1. |

The entry calls it "one of two SHA1 message scheduling instructions": this one performs the final
calculation, after the intermediate one of [`sha1msg1`](sha1msg1.md).

## Related

- [`sha1msg1`](sha1msg1.md) -- the intermediate message calculation.
- [`sha1nexte`](sha1nexte.md) -- adds state variable E to the scheduled dwords.
- [`sha256msg2`](sha256msg2.md) -- the SHA256 counterpart.
