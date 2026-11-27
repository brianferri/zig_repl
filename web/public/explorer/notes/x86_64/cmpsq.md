# `cmpsq` -- **C**o**mp**are **S**tring **Q**uadword

[CMPS/CMPSB/CMPSW/CMPSD/CMPSQ -- Compare String Operands](sdm/cmps.md)

## Opcodes

| Opcode       | Instruction | Description                                                                                                    |
| ------------ | ----------- | -------------------------------------------------------------------------------------------------------------- |
| `REX.W + A7` | `CMPSQ`     | Compares quadword at address (R\|E)SI with quadword at address (R\|E)DI and sets the status flags accordingly. |

The entry calls these the "compare string" instructions and names CMPSQ the "quadword comparison
using REX.W".

For `cmpsq` with DF=0, `rsi = 0x2000` and `rdi = 0x3000`, higher addresses on top:

```
address    before cmpsq                   after cmpsq
0x3008     0x0000000000000000             0x0000000000000000      <- rdi
0x3000     0x6867666564636261   <- rdi    0x6867666564636261
0x2008     0x0000000000000000             0x0000000000000000      <- rsi
0x2000     0x6867666564636261   <- rsi    0x6867666564636261

ZF                                        1
CF                                        0
```

The quadwords at `rsi` and `rdi` are equal, so their difference is 0 and ZF=1. With DF=0 both
registers step up by 8 to the next quadword.

## Related

- [`cmps`](cmps.md) -- the same compare, with the size given by the operands.
- [`cmpsb`](cmpsb.md), [`cmpsw`](cmpsw.md), [`cmpsd`](cmpsd.md) -- compare a byte, word or
  doubleword.
- [`scasq`](scasq.md) -- compares RAX with a string quadword.
