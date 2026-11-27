# `tzcnt` -- **T**railing **Z**ero Bits **C**ou**nt**

[TZCNT -- Count the Number of Trailing Zero Bits](sdm/tzcnt.md)

## Opcodes

| Opcode              | Instruction        | CPUID | Description                                                            |
| ------------------- | ------------------ | ----- | ---------------------------------------------------------------------- |
| `F3 0F BC /r`       | `TZCNT r16, r/m16` | BMI1  | Count the number of trailing zero bits in r/m16, return result in r16. |
| `F3 0F BC /r`       | `TZCNT r32, r/m32` | BMI1  | Count the number of trailing zero bits in r/m32, return result in r32. |
| `F3 REX.W 0F BC /r` | `TZCNT r64, r/m64` | BMI1  | Count the number of trailing zero bits in r/m64, return result in r64. |

A zero source gives the operand size, which is what `@ctz` returns for zero, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L69517)
lowers `@ctz` to this instruction when the target has BMI:

```zig
@ctz(@as(u32, 0))
```

For `tzcnt eax, ecx` with the example's `ecx = 0`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ecx = 0               0x000000   0   0   0   0   0   0   0   0
                    [                 32 zeros                 ]
```

All 32 bits are trailing zeros, so `eax` is 32, and CF=1 marks the zero source.

## Related

- [`bsf`](bsf.md) -- the instruction TZCNT extends, which leaves the destination unmodified on
  zero.
- [`lzcnt`](lzcnt.md) -- counts leading zero bits.
- [`blsi`](blsi.md) -- isolates the lowest set bit.
