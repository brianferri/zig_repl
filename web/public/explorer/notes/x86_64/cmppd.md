# `cmppd` -- **C**o**mp**are **P**acked **D**ouble Precision Floating-Point Values

[CMPPD -- Compare Packed Double Precision Floating-Point Values](sdm/cmppd.md)

## Opcodes

| Opcode           | Instruction                   | CPUID | Description                                                                                                                   |
| ---------------- | ----------------------------- | ----- | ----------------------------------------------------------------------------------------------------------------------------- |
| `66 0F C2 /r ib` | `CMPPD xmm1, xmm2/m128, imm8` | SSE2  | Compare packed double precision floating-point values in xmm2/m128 and xmm1 using bits 2:0 of imm8 as a comparison predicate. |

For `cmppd xmm1, xmm2, imm8`, lane 0 on the right, under each of the eight predicates bits 2:0
of imm8 can pick, every lane becomes all ones (true) or all zeros (false), in hex:

```
lane                                  1                 0
xmm1                                NaN                 1
xmm2                                  2                 2
                     ------------------------------------
imm8 00h EQ_OQ         0000000000000000  0000000000000000
imm8 01h LT_OS         0000000000000000  ffffffffffffffff
imm8 02h LE_OS         0000000000000000  ffffffffffffffff
imm8 03h UNORD_Q       ffffffffffffffff  0000000000000000
imm8 04h NEQ_UQ        ffffffffffffffff  ffffffffffffffff
imm8 05h NLT_US        ffffffffffffffff  0000000000000000
imm8 06h NLE_US        ffffffffffffffff  0000000000000000
imm8 07h ORD_Q         0000000000000000  ffffffffffffffff
```

The NaN in lane 1 makes the pair unordered, so only UNORD and the negated predicates (NEQ, NLT,
NLE) are true there.

## Related

- [`vcmppd`](vcmppd.md) -- the VEX and EVEX forms.
- [`cmpsd`](cmpsd.md) -- compares only the low double precision value.
- [`cmpps`](cmpps.md) -- compares packed single precision values.
- [`comisd`](comisd.md), [`ucomisd`](ucomisd.md) -- compare the low value and set EFLAGS.
