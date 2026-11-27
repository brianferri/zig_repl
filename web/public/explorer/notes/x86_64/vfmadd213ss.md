# `vfmadd213ss` -- **V**EX **F**used **M**ultiply-**Add** **213**, **S**calar **S**ingle Precision

[VFMADD132SS/VFMADD213SS/VFMADD231SS -- Fused Multiply-Add of Scalar Single
Precision Floating-Point Values](sdm/vfmadd132ss.md)

## Opcodes

| Opcode                       | Instruction                                    | CPUID              | Description                                                                                                       |
| ---------------------------- | ---------------------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.66.0F38.W0 A9 /r`   | `VFMADD213SS xmm1, xmm2, xmm3/m32`             | FMA                | Multiply scalar single precision floating-point value from xmm1 and xmm2, add to xmm3/m32 and put result in xmm1. |
| `EVEX.LLIG.66.0F38.W0 A9 /r` | `VFMADD213SS xmm1 {k1}{z}, xmm2, xmm3/m32{er}` | AVX512F OR AVX10.1 | Multiply scalar single precision floating-point value from xmm1 and xmm2, add to xmm3/m32 and put result in xmm1. |

The digits give the operands in the order the instruction uses them: operand 2 times operand 1, plus
operand 3, as the rows say. The `V` stands for the VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

"Fused" means the product is added at infinite precision and rounded once. `@mulAdd` rounds the
same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L171064)
lowers it to the 132, 213 or 231 form. Here the exact product is 1 - 2^-46, which a separate
multiply would round to 1:

```zig
@mulAdd(f32, 1 + 0x1p-23, 1 - 0x1p-23, -1)
```

For `vfmadd213ss xmm1, xmm2, xmm3` with those values in lane 0, in Zig's hex float notation, the
first two rows are multiplied and the third is added:

```
lane                    3            2            1            0
xmm2                   a3           a2           a1  1 + 0x1p-23
xmm1                   b3           b2           b1  1 - 0x1p-23
xmm3                   c3           c2           c1           -1
            ----------------------------------------------------
xmm1                   b3           b2           b1     -0x1p-46
```

Lanes 1 to 3 stay as they were in `xmm1`, and the bits of `ymm1` above 127 are zeroed.

## Related

- [`vfmadd132ss`](vfmadd132ss.md), [`vfmadd231ss`](vfmadd231ss.md) -- the other operand orders.
- [`vfmadd213sd`](vfmadd213sd.md) -- the double precision version.
- [`vfmadd213ps`](vfmadd213ps.md) -- the packed version.
- [`vmulss`](vmulss.md), [`vaddss`](vaddss.md) -- multiply and add, each rounding.
