# `crc32` -- Accumulate **CRC32** Value

[CRC32 -- Accumulate CRC32 Value](sdm/crc32.md)

## Opcodes

| Opcode                 | Instruction        | Description                |
| ---------------------- | ------------------ | -------------------------- |
| `F2 0F 38 F0 /r`       | `CRC32 r32, r/m8`  | Accumulate CRC32 on r/m8.  |
| `F2 0F 38 F1 /r`       | `CRC32 r32, r/m16` | Accumulate CRC32 on r/m16. |
| `F2 0F 38 F1 /r`       | `CRC32 r32, r/m32` | Accumulate CRC32 on r/m32. |
| `F2 REX.W 0F 38 F0 /r` | `CRC32 r64, r/m8`  | Accumulate CRC32 on r/m8.  |
| `F2 REX.W 0F 38 F1 /r` | `CRC32 r64, r/m64` | Accumulate CRC32 on r/m64. |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The `CRC32 r32, r/m8` form carries that note in the SDM.

The SDM uses CRC32 as the name of the checksum it accumulates and doesn't spell it out. A [cyclic
redundancy
check](https://en.wikipedia.org/w/index.php?title=Cyclic_redundancy_check&oldid=1381579923) is an
error-detecting code; the polynomial 11EDC6F41H is the one that article lists as CRC-32C
(Castagnoli), and it names this instruction as the SSE4.2 hardware for it.

## Related

- [`pclmulqdq`](pclmulqdq.md) -- carry-less multiplication of quadwords.
