# `cqo` -- **C**onvert **Q**uadword to Double Quadword

[CWD/CDQ/CQO -- Convert Word to Doubleword/Convert Doubleword to Quadword](sdm/cwd.md)

## Opcodes

| Opcode       | Instruction | Description                   |
| ------------ | ----------- | ----------------------------- |
| `REX.W + 99` | `CQO`       | RDX:RAX:= sign-extend of RAX. |

The entry's title doesn't name CQO; its text says CQO "can be used to produce a double quadword
dividend from a quadword before a quadword division", and doesn't spell out the O.

For `cqo` with `rax = 0xfffffffffffffff9`, the quadword -7:

```
                              rdx                 rax
rax = -7                           0xfffffffffffffff9
          -------------------------------------------
cqo            0xffffffffffffffff  0xfffffffffffffff9
```

Bit 63 of `rax` is 1, so every bit of `rdx` is 1, and `rdx:rax` holds -7 as a double quadword
dividend.

## Related

- [`cwd`](cwd.md), [`cdq`](cdq.md) -- the word and doubleword forms.
- [`cdqe`](cdqe.md) -- sign-extends EAX into RAX.
- [`idiv`](idiv.md) -- the signed division that takes RDX:RAX as its dividend.
