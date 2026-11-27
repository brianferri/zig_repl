# `cmovg` -- **C**onditional **Mov**e if **G**reater

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description                       |
| ------------------ | ------------------ | --------------------------------- |
| `0F 4F /r`         | `CMOVG r16, r/m16` | Move if greater (ZF=0 and SF=OF). |
| `0F 4F /r`         | `CMOVG r32, r/m32` | Move if greater (ZF=0 and SF=OF). |
| `REX.W + 0F 4F /r` | `CMOVG r64, r/m64` | Move if greater (ZF=0 and SF=OF). |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the move happens when
`a > b` as signed numbers.

For `cmp al, bl` with `al = 0x05` and `bl = 0x03`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0101    0x05          5        5
bl              0000 0011    0x03          3        3
             ----------------------------------------
al - bl         0000 0010    0x02          2        2
true difference                            2        2

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here ZF=0, and SF and OF are both 0, so `cmovg ecx, edx` copies `edx` into `ecx`: as signed bytes,
5 > 3.

## Related

- [`cmovnle`](cmovnle.md) -- the same opcode, `0F 4F`.
- [`cmovle`](cmovle.md) -- the opposite condition.
- [`cmova`](cmova.md) -- the unsigned counterpart.
- [`jg`](jg.md) -- jumps on the same condition.
- [`setg`](setg.md) -- sets a byte on the same condition.
