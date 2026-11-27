# `fcmovbe` -- **F**loating-Point **C**onditional **Mov**e if **B**elow or **E**qual

[FCMOVcc -- Floating-Point Conditional Move](sdm/fcmovcc.md)

## Opcodes

| Opcode    | Instruction            | Description                            |
| --------- | ---------------------- | -------------------------------------- |
| `DA D0+i` | `FCMOVBE ST(0), ST(i)` | Move if below or equal (CF=1 or ZF=1). |

> 1. See IA-32 Architecture Compatibility section below.

The Opcode and Compat/Leg Mode column headings carry that note in the SDM. The section it points
to reads:

> The FCMOVcc instructions were introduced to the IA-32 Architecture in the P6 family processors
> and are not available in earlier IA-32 processors.

After [`fcomi`](fcomi.md), CF or ZF is 1 when ST(0) < ST(i), ST(0) = ST(i), or the operands are
unordered.

For `fcomi st, st(1)` and then `fcmovbe st(0), st(1)` with ST(0) = 2.0 and ST(1) = 8.0:

```
                        ST(0)   ST(1)   ZF  PF  CF
before                    2.0     8.0
fcomi st, st(1)           2.0     8.0    0   0   1
fcmovbe st(0), st(1)      8.0     8.0    0   0   1
```

2.0 < 8.0 sets CF, which is enough for below or equal, so the move happens.

## Related

- [`fcmovnbe`](fcmovnbe.md) -- the opposite condition.
- [`cmovbe`](cmovbe.md) -- the integer conditional move on the same condition.
