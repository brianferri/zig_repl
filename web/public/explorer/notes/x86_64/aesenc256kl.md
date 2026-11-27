# `aesenc256kl` -- **AES** **Enc**ryption, **256**-Bit Key, **K**ey **L**ocker

[AESENC256KL -- Perform 14 Rounds of AES Encryption Flow With Key Locker Using 256-Bit
Key](sdm/aesenc256kl.md)

## Opcodes

| Opcode                      | Instruction             | CPUID  | Description                                                                            |
| --------------------------- | ----------------------- | ------ | -------------------------------------------------------------------------------------- |
| `F3 0F 38 DE !(11):rrr:bbb` | `AESENC256KL xmm, m512` | AESKLE | Encrypt xmm using 256-bit AES key indicated by handle at m512 and store result in xmm. |

The letters come from the entry title, which names Key Locker before the 256-bit key. The key
arrives as a handle made by [`encodekey256`](encodekey256.md); ZF reports a handle violation.

## Related

- [`aesdec256kl`](aesdec256kl.md) -- decrypts.
- [`aesenc128kl`](aesenc128kl.md) -- uses a 128-bit key.
- [`aesencwide256kl`](aesencwide256kl.md) -- encrypts eight blocks.
- [`aesenc`](aesenc.md) -- performs one round with a plain round key.
