# `cmpss` -- **C**o**mp**are **S**calar **S**ingle Precision Floating-Point Value

[CMPSS -- Compare Scalar Single Precision Floating-Point Value](sdm/cmpss.md)

## Opcodes

| Opcode           | Instruction                  | CPUID | Description                                                                                                            |
| ---------------- | ---------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------- |
| `F3 0F C2 /r ib` | `CMPSS xmm1, xmm2/m32, imm8` | SSE   | Compare low single precision floating-point value in xmm2/m32 and xmm1 using bits 2:0 of imm8 as comparison predicate. |

For `cmpss xmm1, xmm2, 02h` (LE_OS, less than or equal), the mask in hex, lane 0 on the right:

```
lane                 3         2         1         0
xmm1                a3        a2        a1       1.5
xmm2                b3        b2        b1       2.5
            ----------------------------------------
xmm1                a3        a2        a1  ffffffff
```

Only lane 0 is compared, and it becomes all ones because 1.5 <= 2.5; lanes 1 to 3 of `xmm1` stay
as they were.

## Related

- [`vcmpss`](vcmpss.md) -- the VEX and EVEX forms.
- [`cmpps`](cmpps.md) -- compares all four packed single precision values.
- [`comiss`](comiss.md) -- compares the low value and sets EFLAGS.
- [`ucomiss`](ucomiss.md) -- the unordered compare that sets EFLAGS.
