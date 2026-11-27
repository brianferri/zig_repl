# `cmovng` -- **C**onditional **Mov**e if **N**ot **G**reater

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                            |
| ------------------ | ------------------- | -------------------------------------- |
| `0F 4E /r`         | `CMOVNG r16, r/m16` | Move if not greater (ZF=1 or SF!= OF). |
| `0F 4E /r`         | `CMOVNG r32, r/m32` | Move if not greater (ZF=1 or SF!= OF). |
| `REX.W + 0F 4E /r` | `CMOVNG r64, r/m64` | Move if not greater (ZF=1 or SF!= OF). |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the move happens when
`a <= b` as signed numbers.

For `cmp al, bl` with `al = 0x9c` and `bl = 0x32`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1001 1100    0x9c        156     -100
bl              0011 0010    0x32         50       50
             ----------------------------------------
al - bl         0110 1010    0x6a        106      106
true difference                          106     -150

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    1
```

Here SF=0 and OF=1 differ, so `cmovng ecx, edx` copies `edx` into `ecx`: as signed bytes,
-100 <= 50; the true difference, -150, doesn't fit in a signed byte, which flips the stored sign bit
and sets OF.

## Related

- [`cmovle`](cmovle.md) -- the same opcode, `0F 4E`.
- [`cmovg`](cmovg.md) -- the opposite condition.
- [`cmovna`](cmovna.md) -- the unsigned counterpart.
- [`jng`](jng.md) -- jumps on the same condition.
- [`setng`](setng.md) -- sets a byte on the same condition.
