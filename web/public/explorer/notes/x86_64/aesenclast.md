# `aesenclast` -- **AES** **Enc**ryption Flow, Perform **Last** Round

[AESENCLAST -- Perform Last Round of an AES Encryption Flow](sdm/aesenclast.md)

## Opcodes

| Opcode           | Instruction                  | CPUID | Description                                                                                                                           |
| ---------------- | ---------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 DD /r` | `AESENCLAST xmm1, xmm2/m128` | AES   | Perform the last round of an AES encryption flow, using one 128-bit data (state) from xmm1 with one 128-bit round key from xmm2/m128. |

## Related

- [`vaesenclast`](vaesenclast.md) -- the VEX form.
- [`aesenc`](aesenc.md) -- performs the rounds before the last.
- [`aesdeclast`](aesdeclast.md) -- performs the last round of the decryption flow.
