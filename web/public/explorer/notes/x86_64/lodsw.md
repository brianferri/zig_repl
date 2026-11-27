# `lodsw` -- **Lo**a**d** **S**tring **W**ord

[LODS/LODSB/LODSW/LODSD/LODSQ -- Load String](sdm/lods.md)

## Opcodes

| Opcode | Instruction | Description                                                                                                 |
| ------ | ----------- | ----------------------------------------------------------------------------------------------------------- |
| `AD`   | `LODSW`     | For legacy mode, Load word at address DS:(E)SI into AX. For 64-bit mode load word at address (R)SI into AX. |

The entry calls these the "load string" instructions and names LODSW the "word loaded into AX".

For `lodsw` with DF=0 and `rsi = 0x2000`, higher addresses on top:

```
address    before lodsw               after lodsw
0x2002     0x4443                     0x4443              <- rsi
0x2000     0x4241           <- rsi    0x4241

ax         0x0000                     0x4241
```

The word at `rsi` is loaded into `ax`, and with DF=0 `rsi` steps up by 2 to the next word.

## Related

- [`lods`](lods.md) -- the same load, with the size given by the operand.
- [`lodsb`](lodsb.md), [`lodsd`](lodsd.md), [`lodsq`](lodsq.md) -- load a byte, doubleword or
  quadword.
- [`stosw`](stosw.md) -- stores AX into a string.
