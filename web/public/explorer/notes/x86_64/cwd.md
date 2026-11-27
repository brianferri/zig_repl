# `cwd` -- **C**onvert **W**ord to **D**oubleword

[CWD/CDQ/CQO -- Convert Word to Doubleword/Convert Doubleword to Quadword](sdm/cwd.md)

## Opcodes

| Opcode | Instruction | Description                 |
| ------ | ----------- | --------------------------- |
| `99`   | `CWD`       | DX:AX := sign-extend of AX. |

The entry says CWD "can be used to produce a doubleword dividend from a word before word
division".

For `cwd` with `ax = 0xfff9`, the word -7:

```
                   dx       ax
ax = -7                 0xfff9
          --------------------
cwd            0xffff   0xfff9
```

Bit 15 of `ax` is 1, so every bit of `dx` is 1, and `dx:ax` holds -7 as a doubleword dividend.

## Related

- [`cdq`](cdq.md), [`cqo`](cqo.md) -- the doubleword and quadword forms.
- [`cbw`](cbw.md) -- sign-extends AL into AX.
- [`idiv`](idiv.md) -- the signed division that takes DX:AX as its dividend.
