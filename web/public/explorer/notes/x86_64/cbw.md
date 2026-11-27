# `cbw` -- **C**onvert **B**yte to **W**ord

[CBW/CWDE/CDQE -- Convert Byte to Word/Convert Word to Doubleword/Convert Doubleword to
Quadword](sdm/cbw.md)

## Opcodes

| Opcode | Instruction | Description              |
| ------ | ----------- | ------------------------ |
| `98`   | `CBW`       | AX := sign-extend of AL. |

CBW and CWDE share the opcode; the entry says CBW "is intended for use when the operand-size
attribute is 16".

For `cbw` with `al = 0x80`, the byte -128:

```
byte              1      0
al                    0x80
          ----------------
cbw            0xff   0x80
```

Bit 7 of `al` is 1, so `ah` fills with ones: `ax` is 0xff80, still -128.

## Related

- [`cwde`](cwde.md), [`cdqe`](cdqe.md) -- sign-extend AX into EAX and EAX into RAX.
- [`cwd`](cwd.md) -- sign-extends AX into DX:AX.
- [`movsx`](movsx.md) -- sign-extends between any registers.
