# `cmovna` -- **C**onditional **Mov**e if **N**ot **A**bove

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                       |
| ------------------ | ------------------- | --------------------------------- |
| `0F 46 /r`         | `CMOVNA r16, r/m16` | Move if not above (CF=1 or ZF=1). |
| `0F 46 /r`         | `CMOVNA r32, r/m32` | Move if not above (CF=1 or ZF=1). |
| `REX.W + 0F 46 /r` | `CMOVNA r64, r/m64` | Move if not above (CF=1 or ZF=1). |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the move happens when
`a <= b` as unsigned numbers.

For `cmp al, bl` with `al = 0x7f` and `bl = 0x80`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0111 1111    0x7f        127      127
bl              1000 0000    0x80        128     -128
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                           -1      255

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    1
```

Here CF=1, so `cmovna ecx, edx` copies `edx` into `ecx`: as unsigned bytes, 127 <= 128. As signed
bytes the order is the other way: 127 > -128.

## Related

- [`cmovbe`](cmovbe.md) -- the same opcode, `0F 46`.
- [`cmova`](cmova.md) -- the opposite condition.
- [`cmovng`](cmovng.md) -- the signed counterpart.
- [`jna`](jna.md) -- jumps on the same condition.
- [`setna`](setna.md) -- sets a byte on the same condition.
