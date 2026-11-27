# `fcmovnbe` -- **F**loating-Point **C**onditional **Mov**e if **N**ot **B**elow or **E**qual

[FCMOVcc -- Floating-Point Conditional Move](sdm/fcmovcc.md)

## Opcodes

| Opcode    | Instruction             | Description                                 |
| --------- | ----------------------- | ------------------------------------------- |
| `DB D0+i` | `FCMOVNBE ST(0), ST(i)` | Move if not below or equal (CF=0 and ZF=0). |

> 1. See IA-32 Architecture Compatibility section below.

The Opcode and Compat/Leg Mode column headings carry that note in the SDM. The section it points
to reads:

> The FCMOVcc instructions were introduced to the IA-32 Architecture in the P6 family processors
> and are not available in earlier IA-32 processors.

After [`fcomi`](fcomi.md), CF and ZF are both 0 when ST(0) > ST(i).

For `fcomi st, st(1)` and then `fcmovnbe st(0), st(1)` with ST(0) = 8.0 and ST(1) = 2.0:

```
                        ST(0)   ST(1)   ZF  PF  CF
before                    8.0     2.0
fcomi st, st(1)           8.0     2.0    0   0   0
fcmovnbe st(0), st(1)     2.0     2.0    0   0   0
```

8.0 > 2.0 leaves both CF and ZF clear, so the move happens.

## Related

- [`fcmovbe`](fcmovbe.md) -- the opposite condition.
- [`cmovnbe`](cmovnbe.md) -- the integer conditional move on the same condition.
