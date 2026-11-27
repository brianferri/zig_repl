# `cdq` -- **C**onvert **D**oubleword to **Q**uadword

[CWD/CDQ/CQO -- Convert Word to Doubleword/Convert Doubleword to Quadword](sdm/cwd.md)

## Opcodes

| Opcode | Instruction | Description                    |
| ------ | ----------- | ------------------------------ |
| `99`   | `CDQ`       | EDX:EAX := sign-extend of EAX. |

The entry says CDQ "can be used to produce a quadword dividend from a doubleword before
doubleword division".

For `cdq` with `eax = 100`:

```
                      edx          eax
eax = 100                   0x00000064
          ----------------------------
cdq            0x00000000   0x00000064
```

Bit 31 of `eax` is 0, so every bit of `edx` is 0, and `edx:eax` holds 100 as a quadword dividend.

## Related

- [`cwd`](cwd.md), [`cqo`](cqo.md) -- the word and quadword forms.
- [`cdqe`](cdqe.md) -- sign-extends EAX into RAX.
- [`idiv`](idiv.md) -- the signed division that takes EDX:EAX as its dividend.
