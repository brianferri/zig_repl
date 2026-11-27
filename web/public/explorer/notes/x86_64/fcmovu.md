# `fcmovu` -- **F**loating-Point **C**onditional **Mov**e if **U**nordered

[FCMOVcc -- Floating-Point Conditional Move](sdm/fcmovcc.md)

## Opcodes

| Opcode    | Instruction           | Description               |
| --------- | --------------------- | ------------------------- |
| `DA D8+i` | `FCMOVU ST(0), ST(i)` | Move if unordered (PF=1). |

> 1. See IA-32 Architecture Compatibility section below.

The Opcode and Compat/Leg Mode column headings carry that note in the SDM. The section it points
to reads:

> The FCMOVcc instructions were introduced to the IA-32 Architecture in the P6 family processors
> and are not available in earlier IA-32 processors.

After [`fcomi`](fcomi.md), PF is 1 only when the operands are unordered.

Zig's x86_64 backend lowers `@max` and `@min` on `f80` with `fcmovu` and
[`fcmovnb`](fcmovnb.md), each after an [`fucomi`](fucomi.md), when the target has CMOV
([`@max`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L46445),
[`@min`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L50687)).
The first `fucomi` compares an operand with itself, which comes out unordered when that operand
is a NaN.

For `fucomi st, st(1)` and then `fcmovu st(0), st(1)` with a quiet NaN in ST(0) and 2.0 in ST(1):

```
                        ST(0)   ST(1)   ZF  PF  CF
before                    NaN     2.0
fucomi st, st(1)          NaN     2.0    1   1   1
fcmovu st(0), st(1)       2.0     2.0    1   1   1
```

The NaN makes the compare unordered, which sets PF along with ZF and CF, so the move replaces the
NaN with 2.0.

## Related

- [`fcmovnu`](fcmovnu.md) -- the opposite condition.
- [`cmovp`](cmovp.md) -- the integer conditional move on the same flag, PF=1.
