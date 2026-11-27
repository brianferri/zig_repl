# `lodsd` -- **Lo**a**d** **S**tring **D**oubleword

[LODS/LODSB/LODSW/LODSD/LODSQ -- Load String](sdm/lods.md)

## Opcodes

| Opcode | Instruction | Description                                                                                                     |
| ------ | ----------- | --------------------------------------------------------------------------------------------------------------- |
| `AD`   | `LODSD`     | For legacy mode, Load dword at address DS:(E)SI into EAX. For 64-bit mode load dword at address (R)SI into EAX. |

The entry calls these the "load string" instructions and names LODSD the "doubleword loaded into
EAX".

For `lodsd` with DF=0 and `rsi = 0x2000`, higher addresses on top:

```
address    before lodsd               after lodsd
0x2004     0x48474645                 0x48474645          <- rsi
0x2000     0x44434241       <- rsi    0x44434241

eax        0x00000000                 0x44434241
```

The doubleword at `rsi` is loaded into `eax`, and with DF=0 `rsi` steps up by 4 to the next
doubleword.

## Related

- [`lods`](lods.md) -- the same load, with the size given by the operand.
- [`lodsb`](lodsb.md), [`lodsw`](lodsw.md), [`lodsq`](lodsq.md) -- load a byte, word or
  quadword.
- [`stosd`](stosd.md) -- stores EAX into a string.
