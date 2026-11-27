# `aesdec` -- Perform One Round of an **AES** **Dec**ryption Flow

[AESDEC -- Perform One Round of an AES Decryption Flow](sdm/aesdec.md)

## Opcodes

| Opcode           | Instruction              | CPUID | Description                                                                                                                                                           |
| ---------------- | ------------------------ | ----- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 DE /r` | `AESDEC xmm1, xmm2/m128` | AES   | Perform one round of an AES decryption flow, using the Equivalent Inverse Cipher, using one 128-bit data (state) from xmm1 with one 128-bit round key from xmm2/m128. |

The entry's description says to use it "for all but the last decryption round". The Equivalent
Inverse Cipher takes round keys passed through [`aesimc`](aesimc.md).

## Related

- [`vaesdec`](vaesdec.md) -- the VEX form.
- [`aesdeclast`](aesdeclast.md) -- performs the last round.
- [`aesenc`](aesenc.md) -- performs one round of the encryption flow.
- [`aesimc`](aesimc.md) -- prepares round keys for decryption.
- [`aesdec128kl`](aesdec128kl.md) -- performs all rounds with a Key Locker handle.
