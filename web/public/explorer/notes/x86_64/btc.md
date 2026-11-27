# `btc` -- **B**it **T**est and **C**omplement

[BTC -- Bit Test and Complement](sdm/btc.md)

## Opcodes

| Opcode                | Instruction       | Description                                   |
| --------------------- | ----------------- | --------------------------------------------- |
| `0F BB /r`            | `BTC r/m16, r16`  | Store selected bit in CF flag and complement. |
| `0F BB /r`            | `BTC r/m32, r32`  | Store selected bit in CF flag and complement. |
| `REX.W + 0F BB /r`    | `BTC r/m64, r64`  | Store selected bit in CF flag and complement. |
| `0F BA /7 ib`         | `BTC r/m16, imm8` | Store selected bit in CF flag and complement. |
| `0F BA /7 ib`         | `BTC r/m32, imm8` | Store selected bit in CF flag and complement. |
| `REX.W + 0F BA /7 ib` | `BTC r/m64, imm8` | Store selected bit in CF flag and complement. |

For `btc ax, 6` with `ax = 0x0068`:

```
bit              15 14 13 12 11 10  9  8  7  6  5  4  3  2  1  0    CF
ax = 0x0068       0  0  0  0  0  0  0  0  0  1  1  0  1  0  0  0
            ----------------------------------------------------------
btc ax, 6         0  0  0  0  0  0  0  0  0  0  1  0  1  0  0  0     1
```

CF receives the old bit 6, which is 1, and then bit 6 is complemented: `ax` is 0x0028.

## Related

- [`bt`](bt.md) -- tests the bit and leaves it.
- [`bts`](bts.md), [`btr`](btr.md) -- set or clear the bit.
- [`cmc`](cmc.md) -- complements CF itself.
