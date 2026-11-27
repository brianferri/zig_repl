# `lodsb` -- **Lo**a**d** **S**tring **B**yte

[LODS/LODSB/LODSW/LODSD/LODSQ -- Load String](sdm/lods.md)

## Opcodes

| Opcode | Instruction | Description                                                                                                 |
| ------ | ----------- | ----------------------------------------------------------------------------------------------------------- |
| `AC`   | `LODSB`     | For legacy mode, Load byte at address DS:(E)SI into AL. For 64-bit mode load byte at address (R)SI into AL. |

The entry calls these the "load string" instructions and names LODSB the "byte loaded into
register AL".

For `lodsb` with DF=0 and `rsi = 0x2000`, higher addresses on top:

```
address    before lodsb               after lodsb
0x2001     0x42                       0x42                <- rsi
0x2000     0x41             <- rsi    0x41

al         0x00                       0x41
```

The byte at `rsi` is loaded into `al`, and with DF=0 `rsi` steps up by 1 to the next byte.

## Related

- [`lods`](lods.md) -- the same load, with the size given by the operand.
- [`lodsw`](lodsw.md), [`lodsd`](lodsd.md), [`lodsq`](lodsq.md) -- load a word, doubleword or
  quadword.
- [`stosb`](stosb.md) -- stores AL into a string.
