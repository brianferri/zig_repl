# `cmovnb` -- **C**onditional **Mov**e if **N**ot **B**elow

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description               |
| ------------------ | ------------------- | ------------------------- |
| `0F 43 /r`         | `CMOVNB r16, r/m16` | Move if not below (CF=0). |
| `0F 43 /r`         | `CMOVNB r32, r/m32` | Move if not below (CF=0). |
| `REX.W + 0F 43 /r` | `CMOVNB r64, r/m64` | Move if not below (CF=0). |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the move happens when
`a >= b` as unsigned numbers.

For `cmp al, bl` with `al = 0xc8` and `bl = 0x64`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1100 1000    0xc8        200      -56
bl              0110 0100    0x64        100      100
             ----------------------------------------
al - bl         0110 0100    0x64        100      100
true difference                          100     -156

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here CF=0, so `cmovnb ecx, edx` copies `edx` into `ecx`: as unsigned bytes, 200 >= 100, so the
subtraction doesn't borrow. As signed bytes the order is the other way: -56 < 100.

## Related

- [`cmovae`](cmovae.md), [`cmovnc`](cmovnc.md) -- the same opcode, `0F 43`.
- [`cmovb`](cmovb.md) -- the opposite condition.
- [`cmovnl`](cmovnl.md) -- the signed counterpart.
- [`jnb`](jnb.md) -- jumps on the same condition.
- [`setnb`](setnb.md) -- sets a byte on the same condition.
