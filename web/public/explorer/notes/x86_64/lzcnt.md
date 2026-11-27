# `lzcnt` -- **L**eading **Z**ero Bits **C**ou**nt**

[LZCNT -- Count the Number of Leading Zero Bits](sdm/lzcnt.md)

## Opcodes

| Opcode              | Instruction        | CPUID | Description                                                           |
| ------------------- | ------------------ | ----- | --------------------------------------------------------------------- |
| `F3 0F BD /r`       | `LZCNT r16, r/m16` | LZCNT | Count the number of leading zero bits in r/m16, return result in r16. |
| `F3 0F BD /r`       | `LZCNT r32, r/m32` | LZCNT | Count the number of leading zero bits in r/m32, return result in r32. |
| `F3 REX.W 0F BD /r` | `LZCNT r64, r/m64` | LZCNT | Count the number of leading zero bits in r/m64, return result in r64. |

A zero source gives the operand size, which is what `@clz` returns for zero, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L66412)
lowers `@clz` to this instruction when the target has LZCNT:

```zig
@clz(@as(u32, 0))
```

For `lzcnt eax, ecx` with the example's `ecx = 0`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ecx = 0               0x000000   0   0   0   0   0   0   0   0
                    [                 32 zeros                 ]
```

All 32 bits are leading zeros, so `eax` is 32, and CF=1 marks the zero source.

## Related

- [`bsr`](bsr.md) -- the instruction LZCNT extends, which leaves the destination unmodified on
  zero.
- [`tzcnt`](tzcnt.md) -- counts trailing zero bits.
- [`popcnt`](popcnt.md) -- counts set bits.
