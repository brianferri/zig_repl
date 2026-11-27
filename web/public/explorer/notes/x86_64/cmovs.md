# `cmovs` -- **C**onditional **Mov**e if **S**ign

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description          |
| ------------------ | ------------------ | -------------------- |
| `0F 48 /r`         | `CMOVS r16, r/m16` | Move if sign (SF=1). |
| `0F 48 /r`         | `CMOVS r32, r/m32` | Move if sign (SF=1). |
| `REX.W + 0F 48 /r` | `CMOVS r64, r/m64` | Move if sign (SF=1). |

For `cmp al, bl` with `al = 0x03` and `bl = 0x05`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0011    0x03          3        3
bl              0000 0101    0x05          5        5
             ----------------------------------------
al - bl         1111 1110    0xfe        254       -2
true difference                           -2       -2

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    0
```

Here SF=1, so `cmovs ecx, edx` copies `edx` into `ecx`: bit 7 of the stored difference, 0xfe, is 1.

## Related

- [`cmovns`](cmovns.md) -- the opposite condition.
- [`js`](js.md) -- jumps on the same condition.
- [`sets`](sets.md) -- sets a byte on the same condition.
