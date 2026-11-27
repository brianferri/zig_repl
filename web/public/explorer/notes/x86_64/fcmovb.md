# `fcmovb` -- **F**loating-Point **C**onditional **Mov**e if **B**elow

[FCMOVcc -- Floating-Point Conditional Move](sdm/fcmovcc.md)

## Opcodes

| Opcode    | Instruction           | Description           |
| --------- | --------------------- | --------------------- |
| `DA C0+i` | `FCMOVB ST(0), ST(i)` | Move if below (CF=1). |

> 1. See IA-32 Architecture Compatibility section below.

The Opcode and Compat/Leg Mode column headings carry that note in the SDM. The section it points
to reads:

> The FCMOVcc instructions were introduced to the IA-32 Architecture in the P6 family processors
> and are not available in earlier IA-32 processors.

After [`fcomi`](fcomi.md), CF is 1 when ST(0) < ST(i) or the operands are unordered.

For `fcomi st, st(1)` and then `fcmovb st(0), st(1)` with ST(0) = 2.0 and ST(1) = 8.0:

```
                        ST(0)   ST(1)   ZF  PF  CF
before                    2.0     8.0
fcomi st, st(1)           2.0     8.0    0   0   1
fcmovb st(0), st(1)       8.0     8.0    0   0   1
```

2.0 < 8.0 sets CF, so the move happens and ST(0) ends up with the larger value.

## Related

- [`fcmovnb`](fcmovnb.md) -- the opposite condition.
- [`cmovb`](cmovb.md) -- the integer conditional move on the same condition.
