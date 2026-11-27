# `cmpsw` -- **C**o**mp**are **S**tring **W**ord

[CMPS/CMPSB/CMPSW/CMPSD/CMPSQ -- Compare String Operands](sdm/cmps.md)

## Opcodes

| Opcode | Instruction | Description                                                                                                                                                                                            |
| ------ | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `A7`   | `CMPSW`     | For legacy mode, compare word at address DS:(E)SI with word at address ES:(E)DI; For 64-bit mode compare word at address (R\|E)SI with word at address (R\|E)DI. The status flags are set accordingly. |

The entry calls these the "compare string" instructions and names CMPSW the "word comparison".

For `cmpsw` with DF=0, `rsi = 0x2000` and `rdi = 0x3000`, higher addresses on top:

```
address    before cmpsw               after cmpsw
0x3002     0x6463                     0x6463              <- rdi
0x3000     0x6261           <- rdi    0x6261
0x2002     0x6463                     0x6463              <- rsi
0x2000     0x6261           <- rsi    0x6261

ZF                                    1
CF                                    0
```

The words at `rsi` and `rdi` are equal, so their difference is 0 and ZF=1. With DF=0 both registers
step up by 2 to the next word.

## Related

- [`cmps`](cmps.md) -- the same compare, with the size given by the operands.
- [`cmpsb`](cmpsb.md), [`cmpsd`](cmpsd.md), [`cmpsq`](cmpsq.md) -- compare a byte, doubleword or
  quadword.
- [`scasw`](scasw.md) -- compares AX with a string word.
