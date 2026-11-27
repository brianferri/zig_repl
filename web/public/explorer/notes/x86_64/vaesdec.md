# `vaesdec` -- **V**EX-Encoded Perform One Round of an **AES** **Dec**ryption Flow

[AESDEC -- Perform One Round of an AES Decryption Flow](sdm/aesdec.md)

## Opcodes

| Opcode                       | Instruction                     | CPUID                      | Description                                                                                                                                                                                        |
| ---------------------------- | ------------------------------- | -------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG DE /r`  | `VAESDEC xmm1, xmm2, xmm3/m128` | AES AVX                    | Perform one round of an AES decryption flow, using the Equivalent Inverse Cipher, using one 128-bit data (state) from xmm2 with one 128-bit round key from xmm3/m128; store the result in xmm1.    |
| `VEX.256.66.0F38.WIG DE /r`  | `VAESDEC ymm1, ymm2, ymm3/m256` | VAES                       | Perform one round of an AES decryption flow, using the Equivalent Inverse Cipher, using two 128-bit data (state) from ymm2 with two 128-bit round keys from ymm3/m256; store the result in ymm1.   |
| `EVEX.128.66.0F38.WIG DE /r` | `VAESDEC xmm1, xmm2, xmm3/m128` | VAES (AVX512VL OR AVX10.1) | Perform one round of an AES decryption flow, using the Equivalent Inverse Cipher, using one 128-bit data (state) from xmm2 with one 128-bit round key from xmm3/m128; store the result in xmm1.    |
| `EVEX.256.66.0F38.WIG DE /r` | `VAESDEC ymm1, ymm2, ymm3/m256` | VAES (AVX512VL OR AVX10.1) | Perform one round of an AES decryption flow, using the Equivalent Inverse Cipher, using two 128-bit data (state) from ymm2 with two 128-bit round keys from ymm3/m256; store the result in ymm1.   |
| `EVEX.512.66.0F38.WIG DE /r` | `VAESDEC zmm1, zmm2, zmm3/m512` | VAES (AVX512F OR AVX10.1)  | Perform one round of an AES decryption flow, using the Equivalent Inverse Cipher, using four 128-bit data (state) from zmm2 with four 128-bit round keys from zmm3/m512; store the result in zmm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`aesdec`](aesdec.md) -- the legacy form.
- [`vaesdeclast`](vaesdeclast.md) -- performs the last round of the decryption flow.
- [`vaesenc`](vaesenc.md) -- performs one round of the encryption flow.
- [`vaesimc`](vaesimc.md) -- prepares the round keys for the Equivalent Inverse Cipher.
