# `btr` -- **B**it **T**est and **R**eset

[BTR -- Bit Test and Reset](sdm/btr.md)

## Opcodes

| Opcode                | Instruction       | Description                              |
| --------------------- | ----------------- | ---------------------------------------- |
| `0F B3 /r`            | `BTR r/m16, r16`  | Store selected bit in CF flag and clear. |
| `0F B3 /r`            | `BTR r/m32, r32`  | Store selected bit in CF flag and clear. |
| `REX.W + 0F B3 /r`    | `BTR r/m64, r64`  | Store selected bit in CF flag and clear. |
| `0F BA /6 ib`         | `BTR r/m16, imm8` | Store selected bit in CF flag and clear. |
| `0F BA /6 ib`         | `BTR r/m32, imm8` | Store selected bit in CF flag and clear. |
| `REX.W + 0F BA /6 ib` | `BTR r/m64, imm8` | Store selected bit in CF flag and clear. |

For `btr ax, 3` with `ax = 0x0068`:

```
bit              15 14 13 12 11 10  9  8  7  6  5  4  3  2  1  0    CF
ax = 0x0068       0  0  0  0  0  0  0  0  0  1  1  0  1  0  0  0
            ----------------------------------------------------------
btr ax, 3         0  0  0  0  0  0  0  0  0  1  1  0  0  0  0  0     1
```

CF receives the old bit 3, which is 1, and then bit 3 is cleared: `ax` is 0x0060.

## Related

- [`bt`](bt.md) -- tests the bit and leaves it.
- [`bts`](bts.md), [`btc`](btc.md) -- set or complement the bit.
- [`and`](and.md) -- clears bits with a mask.
