# `cmovnge` -- **C**onditional **Mov**e if **N**ot **G**reater or **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction          | Description                             |
| ------------------ | -------------------- | --------------------------------------- |
| `0F 4C /r`         | `CMOVNGE r16, r/m16` | Move if not greater or equal (SF!= OF). |
| `0F 4C /r`         | `CMOVNGE r32, r/m32` | Move if not greater or equal (SF!= OF). |
| `REX.W + 0F 4C /r` | `CMOVNGE r64, r/m64` | Move if not greater or equal (SF!= OF). |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the move happens when
`a < b` as signed numbers.

For `cmp al, bl` with `al = 0x80` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         0111 1111    0x7f        127      127
true difference                          127     -129

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here SF=0 and OF=1 differ, so `cmovnge ecx, edx` copies `edx` into `ecx`: as signed bytes, -128 < 1;
the true difference, -129, doesn't fit in a signed byte, which flips the stored sign bit and sets
OF.

## Related

- [`cmovl`](cmovl.md) -- the same opcode, `0F 4C`.
- [`cmovge`](cmovge.md) -- the opposite condition.
- [`cmovnae`](cmovnae.md) -- the unsigned counterpart.
- [`jnge`](jnge.md) -- jumps on the same condition.
- [`setnge`](setnge.md) -- sets a byte on the same condition.
