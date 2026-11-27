# `bt` -- **B**it **T**est

[BT -- Bit Test](sdm/bt.md)

## Opcodes

| Opcode                | Instruction      | Description                    |
| --------------------- | ---------------- | ------------------------------ |
| `0F A3 /r`            | `BT r/m16, r16`  | Store selected bit in CF flag. |
| `0F A3 /r`            | `BT r/m32, r32`  | Store selected bit in CF flag. |
| `REX.W + 0F A3 /r`    | `BT r/m64, r64`  | Store selected bit in CF flag. |
| `0F BA /4 ib`         | `BT r/m16, imm8` | Store selected bit in CF flag. |
| `0F BA /4 ib`         | `BT r/m32, imm8` | Store selected bit in CF flag. |
| `REX.W + 0F BA /4 ib` | `BT r/m64, imm8` | Store selected bit in CF flag. |

For `bt ax, 5` with `ax = 0x0068`:

```
bit              15 14 13 12 11 10  9  8  7  6  5  4  3  2  1  0    CF
ax = 0x0068       0  0  0  0  0  0  0  0  0  1  1  0  1  0  0  0
            ----------------------------------------------------------
bt ax, 5          0  0  0  0  0  0  0  0  0  1  1  0  1  0  0  0     1
```

Bit 5 is 1, so CF=1, and `ax` keeps its value.

## Related

- [`bts`](bts.md), [`btr`](btr.md), [`btc`](btc.md) -- test the bit and then set, clear or
  complement it.
- [`test`](test.md) -- ANDs with a mask and sets ZF.
- [`jb`](jb.md), [`jnb`](jnb.md) -- jump on the CF it sets.
