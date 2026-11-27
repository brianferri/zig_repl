# `pmulld` -- **P**acked **Mul**tiply and Store **L**ow Result, **D**words

[PMULLD/PMULLQ -- Multiply Packed Integers and Store Low Result](sdm/pmulld.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                                                                        |
| ---------------- | ------------------------ | ------ | ------------------------------------------------------------------------------------------------------------------ |
| `66 0F 38 40 /r` | `PMULLD xmm1, xmm2/m128` | SSE4_1 | Multiply the packed dword signed integers in xmm1 and xmm2/m128 and store the low 32 bits of each product in xmm1. |

The entry title gives the name up to the L; the D is the doubleword elements the opcode table
names.

Keeping the low 32 bits of each product is wrapping multiplication, the same for signed and
unsigned operands. `*%` on vectors of `i32` does the same, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L24887)
lowers it to this instruction:

```zig
@as(@Vector(4, i32), .{ 0x10000, -3, 7, 2 }) *% @as(@Vector(4, i32), .{ 0x10000, 5, -7, 2 })
```

Lane by lane, lane 0 on the right:

```
lane                    3            2            1            0
a                       2            7           -3        65536
b                       2           -7            5        65536
            ----------------------------------------------------
a * b                   4          -49          -15   4294967296
a *% b                  4          -49          -15            0
```

65536 x 65536 is 2 to the 32nd, a 1 just above the low 32 bits, so lane 0 stores 0.

## Related

- [`vpmulld`](vpmulld.md) -- the VEX form.
- [`pmullw`](pmullw.md) -- the word version.
- [`pmuldq`](pmuldq.md) -- multiplies doublewords into full quadword products.
