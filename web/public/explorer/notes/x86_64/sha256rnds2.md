# `sha256rnds2` -- **SHA256** **R**ou**nds**, Two (**2**)

[SHA256RNDS2 -- Perform Two Rounds of SHA256 Operation](sdm/sha256rnds2.md)

## Opcodes

| Opcode           | Instruction                           | CPUID | Description                                                                                                                                                                                                                                                                                                                          |
| ---------------- | ------------------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `NP 0F 38 CB /r` | `SHA256RNDS2 xmm1, xmm2/m128, <XMM0>` | SHA   | Perform 2 rounds of SHA256 operation using an initial SHA256 state (C,D,G,H) from xmm1, an initial SHA256 state (A,B,E,F) from xmm2/m128, and a pre-computed sum of the next 2 round message dwords and the corresponding round constants from the implicit operand XMM0, storing the updated SHA256 state (A,B,E,F) result in xmm1. |

## Related

- [`sha256msg1`](sha256msg1.md), [`sha256msg2`](sha256msg2.md) -- schedule the message dwords.
- [`sha1rnds4`](sha1rnds4.md) -- the SHA1 counterpart.
