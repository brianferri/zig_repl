# `movs` -- **Mov**e **S**tring

[MOVS/MOVSB/MOVSW/MOVSD/MOVSQ -- Move Data From String to String](sdm/movs.md)

## Opcodes

| Opcode       | Instruction     | Description                                                                                                                  |
| ------------ | --------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `A4`         | `MOVS m8, m8`   | For legacy mode, Move byte from address DS:(E)SI to ES:(E)DI. For 64-bit mode move byte from address (R\|E)SI to (R\|E)DI.   |
| `A5`         | `MOVS m16, m16` | For legacy mode, move word from address DS:(E)SI to ES:(E)DI. For 64-bit mode move word at address (R\|E)SI to (R\|E)DI.     |
| `A5`         | `MOVS m32, m32` | For legacy mode, move dword from address DS:(E)SI to ES:(E)DI. For 64-bit mode move dword from address (R\|E)SI to (R\|E)DI. |
| `REX.W + A5` | `MOVS m64, m64` | Move qword from address (R\|E)SI to (R\|E)DI.                                                                                |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls these
the "move string" instructions. The operands give only the size: the addresses always come from
(R|E)SI and (R|E)DI, which are incremented or decremented after each move, as the DF flag says.

For the byte form, `MOVS m8, m8`, with DF=1, `rsi = 0x2001` and `rdi = 0x3001`, higher addresses
on top:

```
address    before movs                after movs
0x3001     0x00             <- rdi    0x41
0x3000     0x00                       0x00                <- rdi
0x2001     0x41             <- rsi    0x41
0x2000     0x42                       0x42                <- rsi
```

The byte at `rsi`, 0x41, is copied to `rdi`, and with DF=1 both registers step down by 1.

## Related

- [`movsb`](movsb.md), [`movsw`](movsw.md), [`movsd`](movsd.md), [`movsq`](movsq.md) -- the same
  moves, with the size in the mnemonic.
- [`stos`](stos.md) -- stores a register into a string.
- [`lods`](lods.md) -- loads a string element into a register.
- [`cmps`](cmps.md) -- compares two strings.
