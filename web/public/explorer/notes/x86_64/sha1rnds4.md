# `sha1rnds4` -- **SHA1** **R**ou**nds**, Four (**4**)

[SHA1RNDS4 -- Perform Four Rounds of SHA1 Operation](sdm/sha1rnds4.md)

## Opcodes

| Opcode              | Instruction                       | CPUID | Description                                                                                                                                                                                                                                          |
| ------------------- | --------------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 3A CC /r ib` | `SHA1RNDS4 xmm1, xmm2/m128, imm8` | SHA   | Performs four rounds of SHA1 operation operating on SHA1 state (A,B,C,D) from xmm1, with a pre-computed sum of the next 4 round message dwords and state variable E from xmm2/m128. The immediate byte controls logic functions and round constants. |

## Related

- [`sha1nexte`](sha1nexte.md) -- computes the state variable E for the next four rounds.
- [`sha1msg1`](sha1msg1.md), [`sha1msg2`](sha1msg2.md) -- schedule the message dwords.
- [`sha256rnds2`](sha256rnds2.md) -- the SHA256 counterpart.
