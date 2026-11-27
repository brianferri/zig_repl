# `aesenc` -- Perform One Round of an **AES** **Enc**ryption Flow

[AESENC -- Perform One Round of an AES Encryption Flow](sdm/aesenc.md)

## Opcodes

| Opcode           | Instruction              | CPUID | Description                                                                                                                      |
| ---------------- | ------------------------ | ----- | -------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 DC /r` | `AESENC xmm1, xmm2/m128` | AES   | Perform one round of an AES encryption flow, using one 128-bit data (state) from xmm1 with one 128-bit round key from xmm2/m128. |

The entry's description says to use it "for all but the last encryption rounds".

## Related

- [`vaesenc`](vaesenc.md) -- the VEX form.
- [`aesenclast`](aesenclast.md) -- performs the last round.
- [`aesdec`](aesdec.md) -- performs one round of the decryption flow.
- [`aeskeygenassist`](aeskeygenassist.md) -- assists in round key generation.
- [`aesenc128kl`](aesenc128kl.md) -- performs all rounds with a Key Locker handle.
