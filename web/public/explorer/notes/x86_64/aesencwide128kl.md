# `aesencwide128kl` -- **AES** **Enc**ryption, **Wide**, **128**-Bit Key, **K**ey **L**ocker

[AESENCWIDE128KL -- Perform Ten Rounds of AES Encryption Flow With Key Locker on 8 Blocks Using
128-Bit Key](sdm/aesencwide128kl.md)

## Opcodes

| Opcode                      | Instruction                      | CPUID    | Description                                                                                                                         |
| --------------------------- | -------------------------------- | -------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F 38 D8 !(11):000:bbb` | `AESENCWIDE128KL m384, <XMM0-7>` | AES_WIDE | Encrypt XMM0-7 using 128-bit AES key indicated by handle at m384 and store each resultant block back to its corresponding register. |

The letters come from the entry title, which names Key Locker before the 128-bit key. The SDM
doesn't spell out WIDE; the title's "on 8 Blocks" is what it widens to, one block in each of XMM0
to XMM7.

## Related

- [`aesdecwide128kl`](aesdecwide128kl.md) -- decrypts eight blocks.
- [`aesencwide256kl`](aesencwide256kl.md) -- uses a 256-bit key.
- [`aesenc128kl`](aesenc128kl.md) -- encrypts one block.
