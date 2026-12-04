# `blsi` -- Extract **B**it: **L**owest **S**et, **I**solated

[BLSI -- Extract Lowest Set Isolated Bit](sdm/blsi.md)

## Opcodes

| Opcode                 | Instruction       | CPUID | Description                                                 |
| ---------------------- | ----------------- | ----- | ----------------------------------------------------------- |
| `VEX.LZ.0F38.W0 F3 /3` | `BLSI r32, r/m32` | BMI1  | Extract lowest set bit from r/m32 and set that bit in r32.  |
| `VEX.LZ.0F38.W1 F3 /3` | `BLSI r64, r/m64` | BMI1  | Extract lowest set bit from r/m64, and set that bit in r64. |

The letters follow the entry title, Extract Lowest Set Isolated Bit, with the B of Bit first.

For `blsi eax, ebx` with `ebx = 0x68`, computed the way the entry's Operation section does,
`(-SRC) bitwiseAND (SRC)`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ebx = 0x68            0x000000   0   1   1   0   1   0   0   0
-ebx                  0xffffff   1   0   0   1   1   0   0   0
                ----------------------------------------------
blsi eax, ebx         0x000000   0   0   0   0   1   0   0   0
```

Negating flips every bit above the lowest set bit, bit 3, so the AND leaves only that bit set: `eax`
is 0x08.

## Related

- [`blsr`](blsr.md) -- clears the lowest set bit.
- [`blsmsk`](blsmsk.md) -- sets every bit up to the lowest set bit.
- [`tzcnt`](tzcnt.md) -- counts the zero bits below the lowest set bit.
