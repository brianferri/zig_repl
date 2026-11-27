# `aesencwide256kl` -- **AES** **Enc**ryption, **Wide**, **256**-Bit Key, **K**ey **L**ocker

[AESENCWIDE256KL -- Perform 14 Rounds of AES Encryption Flow With Key Locker on 8 Blocks Using
256-Bit Key](sdm/aesencwide256kl.md)

## Opcodes

| Opcode                      | Instruction                      | CPUID    | Description                                                                                                                         |
| --------------------------- | -------------------------------- | -------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F 38 D8 !(11):010:bbb` | `AESENCWIDE256KL m512, <XMM0-7>` | AES_WIDE | Encrypt XMM0-7 using 256-bit AES key indicated by handle at m512 and store each resultant block back to its corresponding register. |

The letters come from the entry title, which names Key Locker before the 256-bit key. The SDM
doesn't spell out WIDE; the title's "on 8 Blocks" is what it widens to, one block in each of XMM0
to XMM7.

## Related

- [`aesdecwide256kl`](aesdecwide256kl.md) -- decrypts eight blocks.
- [`aesencwide128kl`](aesencwide128kl.md) -- uses a 128-bit key.
- [`aesenc256kl`](aesenc256kl.md) -- encrypts one block.
