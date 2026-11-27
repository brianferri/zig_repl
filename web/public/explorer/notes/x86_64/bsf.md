# `bsf` -- **B**it **S**can **F**orward

[BSF -- Bit Scan Forward](sdm/bsf.md)

## Opcodes

| Opcode             | Instruction      | Description                |
| ------------------ | ---------------- | -------------------------- |
| `0F BC /r`         | `BSF r16, r/m16` | Bit scan forward on r/m16. |
| `0F BC /r`         | `BSF r32, r/m32` | Bit scan forward on r/m32. |
| `REX.W + 0F BC /r` | `BSF r64, r/m64` | Bit scan forward on r/m64. |

For a nonzero source the index it finds is the count of trailing zero bits, which Zig's `@ctz`
returns. For a zero source the two differ: BSF leaves the destination unmodified and sets ZF, and
`@ctz` returns the bit width.

```zig
@ctz(@as(u32, 0b0110_1000))
```

For `bsf eax, ecx` with the example's `ecx = 0x68`, scanning up from bit 0:

```
bit                       31-8   7   6   5   4   3   2   1   0
ecx = 0x68            0x000000   0   1   1   0   1   0   0   0
                                                   [  3 zeros  ]
```

Bits 0 to 2 are 0 and bit 3 is the lowest set bit, so `eax` is 3.

## Related

- [`bsr`](bsr.md) -- scans from the most significant bit.
- [`tzcnt`](tzcnt.md) -- counts trailing zeros, with a defined result for zero.
- [`bt`](bt.md) -- tests a single bit.
