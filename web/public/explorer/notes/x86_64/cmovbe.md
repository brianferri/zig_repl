# `cmovbe` -- **C**onditional **Mov**e if **B**elow or **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                            |
| ------------------ | ------------------- | -------------------------------------- |
| `0F 46 /r`         | `CMOVBE r16, r/m16` | Move if below or equal (CF=1 or ZF=1). |
| `0F 46 /r`         | `CMOVBE r32, r/m32` | Move if below or equal (CF=1 or ZF=1). |
| `REX.W + 0F 46 /r` | `CMOVBE r64, r/m64` | Move if below or equal (CF=1 or ZF=1). |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the move happens when
`a <= b` as unsigned numbers.

For `cmp al, bl` with `al = 0x03` and `bl = 0x03`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0011    0x03          3        3
bl              0000 0011    0x03          3        3
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `cmovbe ecx, edx` copies `edx` into `ecx`: as unsigned bytes, 3 <= 3.

## Related

- [`cmovna`](cmovna.md) -- the same opcode, `0F 46`.
- [`cmova`](cmova.md) -- the opposite condition.
- [`cmovle`](cmovle.md) -- the signed counterpart.
- [`jbe`](jbe.md) -- jumps on the same condition.
- [`setbe`](setbe.md) -- sets a byte on the same condition.
