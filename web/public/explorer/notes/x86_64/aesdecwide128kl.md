# `aesdecwide128kl` -- **AES** **Dec**ryption, **Wide**, **128**-Bit Key, **K**ey **L**ocker

[AESDECWIDE128KL -- Perform Ten Rounds of AES Decryption Flow With Key Locker on 8 Blocks Using
128-Bit Key](sdm/aesdecwide128kl.md)

## Opcodes

| Opcode                      | Instruction                      | Description                                                                                                                         |
| --------------------------- | -------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F 38 D8 !(11):001:bbb` | `AESDECWIDE128KL m384, <XMM0-7>` | Decrypt XMM0-7 using 128-bit AES key indicated by handle at m384 and store each resultant block back to its corresponding register. |

The SDM leaves this row's CPUID feature flag cell empty.

The letters come from the entry title, which names Key Locker before the 128-bit key. The SDM
doesn't spell out WIDE; the title's "on 8 Blocks" is what it widens to, one block in each of XMM0
to XMM7.

## Related

- [`aesencwide128kl`](aesencwide128kl.md) -- encrypts eight blocks.
- [`aesdecwide256kl`](aesdecwide256kl.md) -- uses a 256-bit key.
- [`aesdec128kl`](aesdec128kl.md) -- decrypts one block.
