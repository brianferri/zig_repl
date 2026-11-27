# `vfmadd231sd` -- **V**EX **F**used **M**ultiply-**Add** **231**, **S**calar **D**ouble Precision

[VFMADD132SD/VFMADD213SD/VFMADD231SD -- Fused Multiply-Add of Scalar Double
Precision Floating-Point Values](sdm/vfmadd132sd.md)

## Opcodes

| Opcode                       | Instruction                                    | CPUID              | Description                                                                                                       |
| ---------------------------- | ---------------------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.66.0F38.W1 B9 /r`   | `VFMADD231SD xmm1, xmm2, xmm3/m64`             | FMA                | Multiply scalar double precision floating-point value from xmm2 and xmm3/m64, add to xmm1 and put result in xmm1. |
| `EVEX.LLIG.66.0F38.W1 B9 /r` | `VFMADD231SD xmm1 {k1}{z}, xmm2, xmm3/m64{er}` | AVX512F OR AVX10.1 | Multiply scalar double precision floating-point value from xmm2 and xmm3/m64, add to xmm1 and put result in xmm1. |

The digits give the operands in the order the instruction uses them: operand 2 times operand 3, plus
operand 1, as the rows say. The `V` stands for the VEX prefix: "If the VEX prefix is present all the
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

For `vfmadd231sd xmm1, xmm2, xmm3` with those values in lane 0, in Zig's hex float notation, the
first two rows are multiplied and the third is added:

```
lane                    1            0
xmm2                   a1  1 + 0x1p-52
xmm3                   b1  1 - 0x1p-52
xmm1                   c1           -1
            --------------------------
xmm1                   c1    -0x1p-104
```

Lane 1 stays as it was in `xmm1`, and the bits of `ymm1` above 127 are zeroed.

## Related

- [`vfmadd132sd`](vfmadd132sd.md), [`vfmadd213sd`](vfmadd213sd.md) -- the other operand orders.
- [`vfmadd231ss`](vfmadd231ss.md) -- the single precision version.
- [`vfmadd231pd`](vfmadd231pd.md) -- the packed version.
- [`vmulsd`](vmulsd.md), [`vaddsd`](vaddsd.md) -- multiply and add, each rounding.
