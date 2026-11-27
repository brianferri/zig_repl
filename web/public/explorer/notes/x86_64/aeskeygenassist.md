# `aeskeygenassist` -- **AES** Round **Key** **Gen**eration **Assist**

[AESKEYGENASSIST -- AES Round Key Generation Assist](sdm/aeskeygenassist.md)

## Opcodes

| Opcode              | Instruction                             | CPUID | Description                                                                                                                                                                                   |
| ------------------- | --------------------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A DF /r ib` | `AESKEYGENASSIST xmm1, xmm2/m128, imm8` | AES   | Assist in AES round key generation using an 8 bits Round Constant (RCON) specified in the immediate byte, operating on 128 bits of data specified in xmm2/m128 and stores the result in xmm1. |

## Related

- [`vaeskeygenassist`](vaeskeygenassist.md) -- the VEX form.
- [`aesenc`](aesenc.md) -- encrypts with the generated round keys.
- [`aesimc`](aesimc.md) -- prepares round keys for decryption.
