# `fcmovnb` -- **F**loating-Point **C**onditional **Mov**e if **N**ot **B**elow

[FCMOVcc -- Floating-Point Conditional Move](sdm/fcmovcc.md)

## Opcodes

| Opcode    | Instruction            | Description               |
| --------- | ---------------------- | ------------------------- |
| `DB C0+i` | `FCMOVNB ST(0), ST(i)` | Move if not below (CF=0). |

> 1. See IA-32 Architecture Compatibility section below.

The Opcode and Compat/Leg Mode column headings carry that note in the SDM. The section it points
to reads:

> The FCMOVcc instructions were introduced to the IA-32 Architecture in the P6 family processors
> and are not available in earlier IA-32 processors.

After [`fcomi`](fcomi.md), CF is 0 when ST(0) > ST(i) or ST(0) = ST(i).

Zig's x86_64 backend lowers `@max` and `@min` on `f80` with [`fcmovu`](fcmovu.md) and
`fcmovnb`, each after an [`fucomi`](fucomi.md), when the target has CMOV
([`@max`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L46449),
[`@min`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L50689)).

For `fcomi st, st(1)` and then `fcmovnb st(0), st(1)` with ST(0) = 8.0 and ST(1) = 2.0:

```
                        ST(0)   ST(1)   ZF  PF  CF
before                    8.0     2.0
fcomi st, st(1)           8.0     2.0    0   0   0
fcmovnb st(0), st(1)      2.0     2.0    0   0   0
```

8.0 > 2.0 leaves CF clear, so the move happens and ST(0) ends up with the smaller value.

## Related

- [`fcmovb`](fcmovb.md) -- the opposite condition.
- [`cmovnb`](cmovnb.md) -- the integer conditional move on the same condition.
