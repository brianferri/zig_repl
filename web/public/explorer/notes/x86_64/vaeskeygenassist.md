# `vaeskeygenassist` -- **V**EX-Encoded **AES** Round **Key** **Gen**eration **Assist**

[AESKEYGENASSIST -- AES Round Key Generation Assist](sdm/aeskeygenassist.md)

## Opcodes

| Opcode                         | Instruction                              | CPUID                  | Description                                                                                                                                                                                |
| ------------------------------ | ---------------------------------------- | ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F3A.WIG DF /r ib` | `VAESKEYGENASSIST xmm1, xmm2/m128, imm8` | Both AES and AVX flags | Assist in AES round key generation using 8 bits Round Constant (RCON) specified in the immediate byte, operating on 128 bits of data specified in xmm2/m128 and stores the result in xmm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`aeskeygenassist`](aeskeygenassist.md) -- the legacy form.
- [`vaesenc`](vaesenc.md) -- encrypts with the generated round keys.
- [`vaesimc`](vaesimc.md) -- prepares round keys for decryption.
