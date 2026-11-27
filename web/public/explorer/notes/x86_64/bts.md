# `bts` -- **B**it **T**est and **S**et

[BTS -- Bit Test and Set](sdm/bts.md)

## Opcodes

| Opcode                | Instruction       | Description                            |
| --------------------- | ----------------- | -------------------------------------- |
| `0F AB /r`            | `BTS r/m16, r16`  | Store selected bit in CF flag and set. |
| `0F AB /r`            | `BTS r/m32, r32`  | Store selected bit in CF flag and set. |
| `REX.W + 0F AB /r`    | `BTS r/m64, r64`  | Store selected bit in CF flag and set. |
| `0F BA /5 ib`         | `BTS r/m16, imm8` | Store selected bit in CF flag and set. |
| `0F BA /5 ib`         | `BTS r/m32, imm8` | Store selected bit in CF flag and set. |
| `REX.W + 0F BA /5 ib` | `BTS r/m64, imm8` | Store selected bit in CF flag and set. |

For `bts ax, 4` with `ax = 0x0068`:

```
bit              15 14 13 12 11 10  9  8  7  6  5  4  3  2  1  0    CF
ax = 0x0068       0  0  0  0  0  0  0  0  0  1  1  0  1  0  0  0
            ----------------------------------------------------------
bts ax, 4         0  0  0  0  0  0  0  0  0  1  1  1  1  0  0  0     0
```

CF receives the old bit 4, which is 0, and then bit 4 is set: `ax` is 0x0078.

## Related

- [`bt`](bt.md) -- tests the bit and leaves it.
- [`btr`](btr.md), [`btc`](btc.md) -- clear or complement the bit.
- [`or`](or.md) -- sets bits with a mask.
