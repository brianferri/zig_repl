# `vfmadd213sd` -- **V**EX **F**used **M**ultiply-**Add** **213**, **S**calar **D**ouble Precision

[VFMADD132SD/VFMADD213SD/VFMADD231SD -- Fused Multiply-Add of Scalar Double
Precision Floating-Point Values](sdm/vfmadd132sd.md)

## Opcodes

| Opcode                       | Instruction                                    | CPUID              | Description                                                                                                       |
| ---------------------------- | ---------------------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.66.0F38.W1 A9 /r`   | `VFMADD213SD xmm1, xmm2, xmm3/m64`             | FMA                | Multiply scalar double precision floating-point value from xmm1 and xmm2, add to xmm3/m64 and put result in xmm1. |
| `EVEX.LLIG.66.0F38.W1 A9 /r` | `VFMADD213SD xmm1 {k1}{z}, xmm2, xmm3/m64{er}` | AVX512F OR AVX10.1 | Multiply scalar double precision floating-point value from xmm1 and xmm2, add to xmm3/m64 and put result in xmm1. |

The digits give the operands in the order the instruction uses them: operand 2 times operand 1, plus
operand 3, as the rows say. The `V` stands for the VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

"Fused" means the product is added at infinite precision and rounded once. `@mulAdd` rounds the
same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L171064)
lowers it to the 132, 213 or 231 form. Here the exact product is 1 - 2^-104, which a separate
multiply would round to 1:

```zig
@mulAdd(f64, 1 + 0x1p-52, 1 - 0x1p-52, -1)
```

For `vfmadd213sd xmm1, xmm2, xmm3` with those values in lane 0, in Zig's hex float notation, the
first two rows are multiplied and the third is added:

```
lane                    1            0
xmm2                   a1  1 + 0x1p-52
xmm1                   b1  1 - 0x1p-52
xmm3                   c1           -1
            --------------------------
xmm1                   b1    -0x1p-104
```

Lane 1 stays as it was in `xmm1`, and the bits of `ymm1` above 127 are zeroed.

## Related

- [`vfmadd132sd`](vfmadd132sd.md), [`vfmadd231sd`](vfmadd231sd.md) -- the other operand orders.
- [`vfmadd213ss`](vfmadd213ss.md) -- the single precision version.
- [`vfmadd213pd`](vfmadd213pd.md) -- the packed version.
- [`vmulsd`](vmulsd.md), [`vaddsd`](vaddsd.md) -- multiply and add, each rounding.
