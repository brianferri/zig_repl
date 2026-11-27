# `cmovnle` -- **C**onditional **Mov**e if **N**ot **L**ess or **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction          | Description                                 |
| ------------------ | -------------------- | ------------------------------------------- |
| `0F 4F /r`         | `CMOVNLE r16, r/m16` | Move if not less or equal (ZF=0 and SF=OF). |
| `0F 4F /r`         | `CMOVNLE r32, r/m32` | Move if not less or equal (ZF=0 and SF=OF). |
| `REX.W + 0F 4F /r` | `CMOVNLE r64, r/m64` | Move if not less or equal (ZF=0 and SF=OF). |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the move happens when
`a > b` as signed numbers.

For `cmp al, bl` with `al = 0x64` and `bl = 0x9c`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0110 0100    0x64        100      100
bl              1001 1100    0x9c        156     -100
             ----------------------------------------
al - bl         1100 1000    0xc8        200      -56
true difference                          -56      200

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    0
```

Here ZF=0, and SF and OF are both 1, so `cmovnle ecx, edx` copies `edx` into `ecx`: as signed bytes,
100 > -100; the true difference, 200, doesn't fit in a signed byte, which flips the stored sign bit
and sets OF.

## Related

- [`cmovg`](cmovg.md) -- the same opcode, `0F 4F`.
- [`cmovle`](cmovle.md) -- the opposite condition.
- [`cmovnbe`](cmovnbe.md) -- the unsigned counterpart.
- [`jnle`](jnle.md) -- jumps on the same condition.
- [`setnle`](setnle.md) -- sets a byte on the same condition.
