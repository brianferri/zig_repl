# `fcmovne` -- **F**loating-Point **C**onditional **Mov**e if **N**ot **E**qual

[FCMOVcc -- Floating-Point Conditional Move](sdm/fcmovcc.md)

## Opcodes

| Opcode    | Instruction            | Description               |
| --------- | ---------------------- | ------------------------- |
| `DB C8+i` | `FCMOVNE ST(0), ST(i)` | Move if not equal (ZF=0). |

> 1. See IA-32 Architecture Compatibility section below.

The Opcode and Compat/Leg Mode column headings carry that note in the SDM. The section it points
to reads:

> The FCMOVcc instructions were introduced to the IA-32 Architecture in the P6 family processors
> and are not available in earlier IA-32 processors.

After [`fcomi`](fcomi.md), ZF is 0 when ST(0) > ST(i) or ST(0) < ST(i).

For `fcomi st, st(1)` and then `fcmovne st(0), st(1)` with ST(0) = 2.0 and ST(1) = 8.0:

```
                        ST(0)   ST(1)   ZF  PF  CF
before                    2.0     8.0
fcomi st, st(1)           2.0     8.0    0   0   1
fcmovne st(0), st(1)      8.0     8.0    0   0   1
```

The values differ, so ZF = 0 and the move happens.

## Related

- [`fcmove`](fcmove.md) -- the opposite condition.
- [`cmovne`](cmovne.md) -- the integer conditional move on the same condition.
