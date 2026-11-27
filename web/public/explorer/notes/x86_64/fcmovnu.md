# `fcmovnu` -- **F**loating-Point **C**onditional **Mov**e if **N**ot **U**nordered

[FCMOVcc -- Floating-Point Conditional Move](sdm/fcmovcc.md)

## Opcodes

| Opcode    | Instruction            | Description                   |
| --------- | ---------------------- | ----------------------------- |
| `DB D8+i` | `FCMOVNU ST(0), ST(i)` | Move if not unordered (PF=0). |

> 1. See IA-32 Architecture Compatibility section below.

The Opcode and Compat/Leg Mode column headings carry that note in the SDM. The section it points
to reads:

> The FCMOVcc instructions were introduced to the IA-32 Architecture in the P6 family processors
> and are not available in earlier IA-32 processors.

After [`fcomi`](fcomi.md), PF is 0 when ST(0) > ST(i), ST(0) < ST(i), or ST(0) = ST(i).

For `fucomi st, st(1)` and then `fcmovnu st(0), st(1)` with ST(0) = 2.0 and ST(1) = 8.0:

```
                        ST(0)   ST(1)   ZF  PF  CF
before                    2.0     8.0
fucomi st, st(1)          2.0     8.0    0   0   1
fcmovnu st(0), st(1)      8.0     8.0    0   0   1
```

Both values are numbers, so PF = 0 and the move happens.

## Related

- [`fcmovu`](fcmovu.md) -- the opposite condition.
- [`cmovnp`](cmovnp.md) -- the integer conditional move on the same flag, PF=0.
