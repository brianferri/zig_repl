# `lods` -- **Lo**a**d** **S**tring

[LODS/LODSB/LODSW/LODSD/LODSQ -- Load String](sdm/lods.md)

## Opcodes

| Opcode       | Instruction | Description                                                                                                     |
| ------------ | ----------- | --------------------------------------------------------------------------------------------------------------- |
| `AC`         | `LODS m8`   | For legacy mode, Load byte at address DS:(E)SI into AL. For 64-bit mode load byte at address (R)SI into AL.     |
| `AD`         | `LODS m16`  | For legacy mode, Load word at address DS:(E)SI into AX. For 64-bit mode load word at address (R)SI into AX.     |
| `AD`         | `LODS m32`  | For legacy mode, Load dword at address DS:(E)SI into EAX. For 64-bit mode load dword at address (R)SI into EAX. |
| `REX.W + AD` | `LODS m64`  | Load qword at address (R)SI into RAX.                                                                           |

The operand only gives the size: the entry says the location is always DS:(E)SI, which steps
forward or back after each load as the DF flag says.

For the byte form, `LODS m8`, with DF=1 and `rsi = 0x2001`, higher addresses on top:

```
address    before lods                after lods
0x2001     0x41             <- rsi    0x41
0x2000     0x42                       0x42                <- rsi

al         0x00                       0x41
```

The byte at `rsi` is loaded into `al`, and with DF=1 `rsi` steps down by 1.

## Related

- [`lodsb`](lodsb.md), [`lodsw`](lodsw.md), [`lodsd`](lodsd.md), [`lodsq`](lodsq.md) -- the
  forms that name the size in the mnemonic.
- [`stos`](stos.md) -- stores the accumulator into a string.
- [`movs`](movs.md) -- moves from string to string.
