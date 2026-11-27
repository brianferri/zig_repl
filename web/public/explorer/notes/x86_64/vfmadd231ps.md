# `vfmadd231ps` -- **V**EX **F**used **M**ultiply-**Add** **231**, **P**acked **S**ingle Precision

[VFMADD132PS/VFMADD213PS/VFMADD231PS -- Fused Multiply-Add of Packed Single
Precision Floating-Point Values](sdm/vfmadd132ps.md)

## Opcodes

| Opcode                      | Instruction                                             | CPUID                             | Description                                                                                                                 |
| --------------------------- | ------------------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 B8 /r`  | `VFMADD231PS xmm1, xmm2, xmm3/m128`                     | FMA                               | Multiply packed single precision floating-point values from xmm2 and xmm3/mem, add to xmm1 and put result in xmm1.          |
| `VEX.256.66.0F38.0 B8 /r`   | `VFMADD231PS ymm1, ymm2, ymm3/m256`                     | FMA                               | Multiply packed single precision floating-point values from ymm2 and ymm3/mem, add to ymm1 and put result in ymm1.          |
| `EVEX.128.66.0F38.W0 B8 /r` | `VFMADD231PS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed single precision floating-point values from xmm2 and xmm3/m128/m32bcst, add to xmm1 and put result in xmm1. |
| `EVEX.256.66.0F38.W0 B8 /r` | `VFMADD231PS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed single precision floating-point values from ymm2 and ymm3/m256/m32bcst, add to ymm1 and put result in ymm1. |
| `EVEX.512.66.0F38.W0 B8 /r` | `VFMADD231PS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst{er}` | AVX512F OR AVX10.1                | Multiply packed single precision floating-point values from zmm2 and zmm3/m512/m32bcst, add to zmm1 and put result in zmm1. |

The digits give the operands in the order the instruction uses them: operand 2 times operand 3, plus
operand 1, as the rows say. The `V` stands for the VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

"Fused" means the product is added at infinite precision and rounded once. `@mulAdd` rounds the
same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L171064)
lowers it to the 132, 213 or 231 form. Here the exact product is 1 - 2^-46, which a separate
multiply would round to 1:

```zig
@mulAdd(@Vector(2, f32), .{ 1 + 0x1p-23, 2 }, .{ 1 - 0x1p-23, 3 }, .{ -1, 1 })
```

For `vfmadd231ps xmm1, xmm2, xmm3` with those values in Zig's hex float notation, lane 0 on the
right, the first two rows are multiplied and the third is added:

```
lane                    1            0
xmm2                    2  1 + 0x1p-23
xmm3                    3  1 - 0x1p-23
xmm1                    1           -1
            --------------------------
xmm1                    7     -0x1p-46
```

`xmm1` is both the addend and the destination; `xmm2` and `xmm3` are left as they were.

## Related

- [`vfmadd132ps`](vfmadd132ps.md), [`vfmadd213ps`](vfmadd213ps.md) -- the other operand orders.
- [`vfmadd231pd`](vfmadd231pd.md) -- the double precision version.
- [`vfmadd231ss`](vfmadd231ss.md) -- the scalar version.
- [`vmulps`](vmulps.md), [`vaddps`](vaddps.md) -- multiply and add, each rounding.
