# `aesdeclast` -- **AES** **Dec**ryption Flow, Perform **Last** Round

[AESDECLAST -- Perform Last Round of an AES Decryption Flow](sdm/aesdeclast.md)

## Opcodes

| Opcode           | Instruction                  | CPUID | Description                                                                                                                                                                |
| ---------------- | ---------------------------- | ----- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 DF /r` | `AESDECLAST xmm1, xmm2/m128` | AES   | Perform the last round of an AES decryption flow, using the Equivalent Inverse Cipher, using one 128-bit data (state) from xmm1 with one 128-bit round key from xmm2/m128. |

## Related

- [`vaesdeclast`](vaesdeclast.md) -- the VEX form.
- [`aesdec`](aesdec.md) -- performs the rounds before the last.
- [`aesenclast`](aesenclast.md) -- performs the last round of the encryption flow.
