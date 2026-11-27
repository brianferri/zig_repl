# `aesenc128kl` -- **AES** **Enc**ryption, **128**-Bit Key, **K**ey **L**ocker

[AESENC128KL -- Perform Ten Rounds of AES Encryption Flow With Key Locker Using 128-Bit
Key](sdm/aesenc128kl.md)

## Opcodes

| Opcode                      | Instruction             | CPUID  | Description                                                                            |
| --------------------------- | ----------------------- | ------ | -------------------------------------------------------------------------------------- |
| `F3 0F 38 DC !(11):rrr:bbb` | `AESENC128KL xmm, m384` | AESKLE | Encrypt xmm using 128-bit AES key indicated by handle at m384 and store result in xmm. |

The letters come from the entry title, which names Key Locker before the 128-bit key. The key
arrives as a handle made by [`encodekey128`](encodekey128.md); ZF reports a handle violation.

## Related

- [`aesdec128kl`](aesdec128kl.md) -- decrypts.
- [`aesenc256kl`](aesenc256kl.md) -- uses a 256-bit key.
- [`aesencwide128kl`](aesencwide128kl.md) -- encrypts eight blocks.
- [`aesenc`](aesenc.md) -- performs one round with a plain round key.
