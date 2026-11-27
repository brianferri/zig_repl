# `aesdec128kl` -- **AES** **Dec**ryption, **128**-Bit Key, **K**ey **L**ocker

[AESDEC128KL -- Perform Ten Rounds of AES Decryption Flow With Key Locker Using 128-Bit
Key](sdm/aesdec128kl.md)

## Opcodes

| Opcode                      | Instruction             | CPUID  | Description                                                                            |
| --------------------------- | ----------------------- | ------ | -------------------------------------------------------------------------------------- |
| `F3 0F 38 DD !(11):rrr:bbb` | `AESDEC128KL xmm, m384` | AESKLE | Decrypt xmm using 128-bit AES key indicated by handle at m384 and store result in xmm. |

The letters come from the entry title, which names Key Locker before the 128-bit key. The key
arrives as a handle made by [`encodekey128`](encodekey128.md); ZF reports a handle violation.

## Related

- [`aesenc128kl`](aesenc128kl.md) -- encrypts.
- [`aesdec256kl`](aesdec256kl.md) -- uses a 256-bit key.
- [`aesdecwide128kl`](aesdecwide128kl.md) -- decrypts eight blocks.
- [`aesdec`](aesdec.md) -- performs one round with a plain round key.
