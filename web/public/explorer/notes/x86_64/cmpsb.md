# `cmpsb` -- **C**o**mp**are **S**tring **B**yte

[CMPS/CMPSB/CMPSW/CMPSD/CMPSQ -- Compare String Operands](sdm/cmps.md)

## Opcodes

| Opcode | Instruction | Description                                                                                                                                                                                            |
| ------ | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `A6`   | `CMPSB`     | For legacy mode, compare byte at address DS:(E)SI with byte at address ES:(E)DI; For 64-bit mode compare byte at address (R\|E)SI with byte at address (R\|E)DI. The status flags are set accordingly. |

The entry calls these the "compare string" instructions and names CMPSB the "byte comparison".

For `cmpsb` with DF=0, `rsi = 0x2000` and `rdi = 0x3000`, higher addresses on top:

```
address    before cmpsb               after cmpsb
0x3001     0x62                       0x62                <- rdi
0x3000     0x62             <- rdi    0x62
0x2001     0x62                       0x62                <- rsi
0x2000     0x61             <- rsi    0x61

ZF                                    0
CF                                    1
```

The byte at `rsi` minus the byte at `rdi`, 0x61 - 0x62, borrows, so ZF=0 and CF=1. With DF=0 both
registers step up by 1 to the next byte.

## Related

- [`cmps`](cmps.md) -- the same compare, with the size given by the operands.
- [`cmpsw`](cmpsw.md), [`cmpsd`](cmpsd.md), [`cmpsq`](cmpsq.md) -- compare a word, doubleword or
  quadword.
- [`scasb`](scasb.md) -- compares AL with a string byte.
