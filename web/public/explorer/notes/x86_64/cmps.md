# `cmps` -- **C**o**mp**are **S**tring Operands

[CMPS/CMPSB/CMPSW/CMPSD/CMPSQ -- Compare String Operands](sdm/cmps.md)

## Opcodes

| Opcode       | Instruction     | Description                                                                                                                                                                                            |
| ------------ | --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `A6`         | `CMPS m8, m8`   | For legacy mode, compare byte at address DS:(E)SI with byte at address ES:(E)DI; For 64-bit mode compare byte at address (R\|E)SI to byte at address (R\|E)DI. The status flags are set accordingly.   |
| `A7`         | `CMPS m16, m16` | For legacy mode, compare word at address DS:(E)SI with word at address ES:(E)DI; For 64-bit mode compare word at address (R\|E)SI with word at address (R\|E)DI. The status flags are set accordingly. |
| `A7`         | `CMPS m32, m32` | For legacy mode, compare dword at address DS:(E)SI at dword at address ES:(E)DI; For 64-bit mode compare dword at address (R\|E)SI at dword at address (R\|E)DI. The status flags are set accordingly. |
| `REX.W + A7` | `CMPS m64, m64` | Compares quadword at address (R\|E)SI with quadword at address (R\|E)DI and sets the status flags accordingly.                                                                                         |

The operands only give the size: the entry says the source operands always come from DS:(E)SI (or
RSI) and ES:(E)DI (or RDI). After the comparison both registers step forward or back by the
operand size, as the DF flag says.

For the byte form, `CMPS m8, m8`, with DF=1, `rsi = 0x2001` and `rdi = 0x3001`, higher addresses
on top:

```
address    before cmps                after cmps
0x3001     0x62             <- rdi    0x62
0x3000     0x62                       0x62                <- rdi
0x2001     0x61             <- rsi    0x61
0x2000     0x62                       0x62                <- rsi

ZF                                    0
CF                                    1
```

The byte at `rsi` minus the byte at `rdi`, 0x61 - 0x62, borrows, so ZF=0 and CF=1. With DF=1 both
registers step down by 1.

## Related

- [`cmpsb`](cmpsb.md), [`cmpsw`](cmpsw.md), [`cmpsd`](cmpsd.md), [`cmpsq`](cmpsq.md) -- the
  forms that name the size in the mnemonic.
- [`cmp`](cmp.md) -- compares two operands anywhere.
- [`scas`](scas.md) -- compares the accumulator with a string.
- [`cld`](cld.md), [`std`](std.md) -- clear and set DF.
