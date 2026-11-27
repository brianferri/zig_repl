# `aesdecwide256kl` -- **AES** **Dec**ryption, **Wide**, **256**-Bit Key, **K**ey **L**ocker

[AESDECWIDE256KL -- Perform 14 Rounds of AES Decryption Flow With Key Locker on 8 Blocks Using
256-Bit Key](sdm/aesdecwide256kl.md)

## Opcodes

| Opcode                      | Instruction                      | CPUID    | Description                                                                                                                         |
| --------------------------- | -------------------------------- | -------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F 38 D8 !(11):011:bbb` | `AESDECWIDE256KL m512, <XMM0-7>` | AES_WIDE | Decrypt XMM0-7 using 256-bit AES key indicated by handle at m512 and store each resultant block back to its corresponding register. |

The letters come from the entry title, which names Key Locker before the 256-bit key. The SDM
doesn't spell out WIDE; the title's "on 8 Blocks" is what it widens to, one block in each of XMM0
to XMM7.

## Related

- [`aesencwide256kl`](aesencwide256kl.md) -- encrypts eight blocks.
- [`aesdecwide128kl`](aesdecwide128kl.md) -- uses a 128-bit key.
- [`aesdec256kl`](aesdec256kl.md) -- decrypts one block.
