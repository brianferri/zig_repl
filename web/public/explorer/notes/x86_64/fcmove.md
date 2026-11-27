# `fcmove` -- **F**loating-Point **C**onditional **Mov**e if **E**qual

[FCMOVcc -- Floating-Point Conditional Move](sdm/fcmovcc.md)

## Opcodes

| Opcode    | Instruction           | Description           |
| --------- | --------------------- | --------------------- |
| `DA C8+i` | `FCMOVE ST(0), ST(i)` | Move if equal (ZF=1). |

> 1. See IA-32 Architecture Compatibility section below.

The Opcode and Compat/Leg Mode column headings carry that note in the SDM. The section it points
to reads:

> The FCMOVcc instructions were introduced to the IA-32 Architecture in the P6 family processors
> and are not available in earlier IA-32 processors.

After [`fcomi`](fcomi.md), ZF is 1 when ST(0) = ST(i) or the operands are unordered.

For `fucomi st, st(1)` and then `fcmove st(0), st(1)` with ST(0) = -0.0 and ST(1) = +0.0:

```
                        ST(0)   ST(1)   ZF  PF  CF
before                   -0.0    +0.0
fucomi st, st(1)         -0.0    +0.0    1   0   0
fcmove st(0), st(1)      +0.0    +0.0    1   0   0
```

The two zeros compare equal, so ZF = 1 and the move replaces -0.0 with +0.0.

## Related

- [`fcmovne`](fcmovne.md) -- the opposite condition.
- [`cmove`](cmove.md) -- the integer conditional move on the same condition.
