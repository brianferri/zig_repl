# `aesdec256kl` -- **AES** **Dec**ryption, **256**-Bit Key, **K**ey **L**ocker

[AESDEC256KL -- Perform 14 Rounds of AES Decryption Flow With Key Locker Using 256-Bit
Key](sdm/aesdec256kl.md)

## Opcodes

| Opcode                      | Instruction             | CPUID  | Description                                                                            |
| --------------------------- | ----------------------- | ------ | -------------------------------------------------------------------------------------- |
| `F3 0F 38 DF !(11):rrr:bbb` | `AESDEC256KL xmm, m512` | AESKLE | Decrypt xmm using 256-bit AES key indicated by handle at m512 and store result in xmm. |

The letters come from the entry title, which names Key Locker before the 256-bit key. The key
arrives as a handle made by [`encodekey256`](encodekey256.md); ZF reports a handle violation.

## Related

- [`aesenc256kl`](aesenc256kl.md) -- encrypts.
- [`aesdec128kl`](aesdec128kl.md) -- uses a 128-bit key.
- [`aesdecwide256kl`](aesdecwide256kl.md) -- decrypts eight blocks.
- [`aesdec`](aesdec.md) -- performs one round with a plain round key.
