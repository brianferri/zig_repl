# `cmovns` -- **C**onditional **Mov**e if **N**ot **S**ign

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description              |
| ------------------ | ------------------- | ------------------------ |
| `0F 49 /r`         | `CMOVNS r16, r/m16` | Move if not sign (SF=0). |
| `0F 49 /r`         | `CMOVNS r32, r/m32` | Move if not sign (SF=0). |
| `REX.W + 0F 49 /r` | `CMOVNS r64, r/m64` | Move if not sign (SF=0). |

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

Here SF=0, so `cmovns ecx, edx` copies `edx` into `ecx`: bit 7 of the stored difference, 0x02, is 0.

## Related

- [`cmovs`](cmovs.md) -- the opposite condition.
- [`jns`](jns.md) -- jumps on the same condition.
- [`setns`](setns.md) -- sets a byte on the same condition.
