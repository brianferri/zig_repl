# `cwde` -- **C**onvert **W**ord to **D**oubleword

[CBW/CWDE/CDQE -- Convert Byte to Word/Convert Word to Doubleword/Convert Doubleword to
Quadword](sdm/cbw.md)

## Opcodes

| Opcode | Instruction | Description               |
| ------ | ----------- | ------------------------- |
| `98`   | `CWDE`      | EAX := sign-extend of AX. |

The entry calls CWDE "convert word to double-word" and doesn't spell out its final E. CBW and
CWDE share the opcode; CWDE "is intended for use when the operand-size attribute is 32".

For `cwde` with `ax = 0x7fff`, the word 32767:

```
word                1        0
ax                      0x7fff
          --------------------
cwde           0x0000   0x7fff
```

Bit 15 of `ax` is 0, so the upper word of `eax` fills with zeros: `eax` is 0x00007fff, still 32767.

## Related

- [`cbw`](cbw.md), [`cdqe`](cdqe.md) -- sign-extend AL into AX and EAX into RAX.
- [`cwd`](cwd.md) -- sign-extends AX into DX:AX.
- [`movsx`](movsx.md) -- sign-extends between any registers.
