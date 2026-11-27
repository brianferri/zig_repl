# `bsr` -- **B**it **S**can **R**everse

[BSR -- Bit Scan Reverse](sdm/bsr.md)

## Opcodes

| Opcode             | Instruction      | Description                |
| ------------------ | ---------------- | -------------------------- |
| `0F BD /r`         | `BSR r16, r/m16` | Bit scan reverse on r/m16. |
| `0F BD /r`         | `BSR r32, r/m32` | Bit scan reverse on r/m32. |
| `REX.W + 0F BD /r` | `BSR r64, r/m64` | Bit scan reverse on r/m64. |

For a nonzero source the index it finds is the bit width minus 1 minus the count of leading zero
bits, which Zig's `@clz` returns. For a zero source BSR leaves the destination unmodified and sets
ZF.

```zig
31 - @clz(@as(u32, 0b0110_1000))
```

For `bsr eax, ecx` with the example's `ecx = 0x68`, scanning down from bit 31:

```
bit                       31-8   7   6   5   4   3   2   1   0
ecx = 0x68            0x000000   0   1   1   0   1   0   0   0
                    [   25 zeros   ]
```

Bit 6 is the highest set bit, so `eax` is 6. The 25 zeros above it are the count `@clz` returns,
and 31 - 25 = 6.

## Related

- [`bsf`](bsf.md) -- scans from the least significant bit.
- [`lzcnt`](lzcnt.md) -- counts leading zeros, with a defined result for zero.
- [`bt`](bt.md) -- tests a single bit.
