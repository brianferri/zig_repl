# `cdqe` -- **C**onvert **D**oubleword to **Q**uadword

[CBW/CWDE/CDQE -- Convert Byte to Word/Convert Word to Doubleword/Convert Doubleword to
Quadword](sdm/cbw.md)

## Opcodes

| Opcode       | Instruction | Description                |
| ------------ | ----------- | -------------------------- |
| `REX.W + 98` | `CDQE`      | RAX := sign-extend of EAX. |

The entry's title calls CDQE "Convert Doubleword to Quadword" and doesn't spell out its final E.

For `cdqe` with `eax = 0xfffffff9`, the doubleword -7:

```
dword                   1            0
eax                         0xfffffff9
          ----------------------------
cdqe           0xffffffff   0xfffffff9
```

Bit 31 of `eax` is 1, so the upper doubleword of `rax` fills with ones: `rax` is
0xfffffffffffffff9, still -7.

## Related

- [`cbw`](cbw.md), [`cwde`](cwde.md) -- sign-extend AL into AX and AX into EAX.
- [`cdq`](cdq.md) -- sign-extends EAX into EDX:EAX.
- [`movsxd`](movsxd.md) -- sign-extends a doubleword into any 64-bit register.
