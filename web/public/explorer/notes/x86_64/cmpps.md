# `cmpps` -- **C**o**mp**are **P**acked **S**ingle Precision Floating-Point Values

[CMPPS -- Compare Packed Single Precision Floating-Point Values](sdm/cmpps.md)

## Opcodes

| Opcode           | Instruction                   | CPUID | Description                                                                                                                   |
| ---------------- | ----------------------------- | ----- | ----------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F C2 /r ib` | `CMPPS xmm1, xmm2/m128, imm8` | SSE   | Compare packed single precision floating-point values in xmm2/m128 and xmm1 using bits 2:0 of imm8 as a comparison predicate. |

For `cmpps xmm1, xmm2, imm8`, lane 0 on the right, under each of the eight predicates bits 2:0
of imm8 can pick, every lane becomes all ones (true) or all zeros (false), in hex:

```
lane                          3         2         1         0
xmm1                        NaN         3         2         1
xmm2                          1         2         2         2
                     ----------------------------------------
imm8 00h EQ_OQ         00000000  00000000  ffffffff  00000000
imm8 01h LT_OS         00000000  00000000  00000000  ffffffff
imm8 02h LE_OS         00000000  00000000  ffffffff  ffffffff
imm8 03h UNORD_Q       ffffffff  00000000  00000000  00000000
imm8 04h NEQ_UQ        ffffffff  ffffffff  00000000  ffffffff
imm8 05h NLT_US        ffffffff  ffffffff  ffffffff  00000000
imm8 06h NLE_US        ffffffff  ffffffff  00000000  00000000
imm8 07h ORD_Q         00000000  ffffffff  ffffffff  ffffffff
```

The NaN in lane 3 makes the pair unordered, so only UNORD and the negated predicates (NEQ, NLT,
NLE) are true there.

## Related

- [`vcmpps`](vcmpps.md) -- the VEX and EVEX forms.
- [`cmpss`](cmpss.md) -- compares only the low single precision value.
- [`cmppd`](cmppd.md) -- compares packed double precision values.
- [`comiss`](comiss.md) -- compares the low value and sets EFLAGS.
