# `sha1nexte` -- **SHA1** **Next** **E**: Calculate SHA1 State Variable E After Four Rounds

[SHA1NEXTE -- Calculate SHA1 State Variable E After Four Rounds](sdm/sha1nexte.md)

## Opcodes

| Opcode           | Instruction                 | CPUID | Description                                                                                                                                                                                                                                                            |
| ---------------- | --------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 38 C8 /r` | `SHA1NEXTE xmm1, xmm2/m128` | SHA   | Calculates SHA1 state variable E after four rounds of operation from the current SHA1 state variable A in xmm1. The calculated value of the SHA1 state variable E is added to the scheduled dwords in xmm2/m128, and stored with some of the scheduled dwords in xmm1. |

The SDM doesn't spell out NEXT; the E it calculates is the one for the next four rounds, the value
of state variable E after the current four.

## Related

- [`sha1rnds4`](sha1rnds4.md) -- takes the sum this produces as its second operand.
- [`sha1msg2`](sha1msg2.md) -- computes the scheduled dwords.
