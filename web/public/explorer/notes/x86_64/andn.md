# `andn` -- Logical **AND** **N**OT

[ANDN -- Logical AND NOT](sdm/andn.md)

## Opcodes

| Opcode                  | Instruction              | CPUID | Description                                                    |
| ----------------------- | ------------------------ | ----- | -------------------------------------------------------------- |
| `VEX.LZ.0F38.W0 F2 /r`  | `ANDN r32a, r32b, r/m32` | BMI1  | Bitwise AND of inverted r32b with r/m32, store result in r32a. |
| `VEX.LZ. 0F38.W1 F2 /r` | `ANDN r64a, r64b, r/m64` | BMI1  | Bitwise AND of inverted r64b with r/m64, store result in r64a. |

The first source is the one inverted, so `andn a, b, c` computes `~b & c`, the way
[`pandn`](pandn.md) inverts its destination.

For `andn eax, ebx, ecx` with `ebx = 0x0f` and `ecx = 0xaa`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ebx                   0x000000   0   0   0   0   1   1   1   1
NOT ebx               0xffffff   1   1   1   1   0   0   0   0
ecx                   0x000000   1   0   1   0   1   0   1   0
                ----------------------------------------------
andn eax, ebx, ecx    0x000000   1   0   1   0   0   0   0   0
```

The inverted `ebx` lets bits 4 to 31 of `ecx` through and clears bits 0 to 3, so `eax` is 0xa0.

## Related

- [`and`](and.md) -- ANDs the operands as they are.
- [`not`](not.md) -- inverts alone.
- [`pandn`](pandn.md), [`andnps`](andnps.md) -- the SSE versions.
