# `vcvtph2ps` -- **V**EX **C**on**v**er**t** **P**acked **H**alf to (**2**) **P**acked **S**ingle

[VCVTPH2PS/VCVTPH2PSX -- Convert Packed FP16 Values to Single Precision Floating-Point
Values](sdm/vcvtph2ps.md)

## Opcodes

| Opcode                      | Instruction                               | CPUID                             | Description                                                                                                                       |
| --------------------------- | ----------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 13 /r`  | `VCVTPH2PS xmm1, xmm2/m64`                | F16C                              | Convert four packed FP16 values in xmm2/m64 to packed single precision floating-point value in xmm1.                              |
| `VEX.256.66.0F38.W0 13 /r`  | `VCVTPH2PS ymm1, xmm2/m128`               | F16C                              | Convert eight packed FP16 values in xmm2/m128 to packed single precision floating-point value in ymm1.                            |
| `EVEX.128.66.0F38.W0 13 /r` | `VCVTPH2PS xmm1 {k1}{z}, xmm2/m64`        | (AVX512VL AND AVX512F) OR AVX10.1 | Convert four packed FP16 values in xmm2/m64 to packed single precision floating-point values in xmm1 subject to writemask k1.     |
| `EVEX.256.66.0F38.W0 13 /r` | `VCVTPH2PS ymm1 {k1}{z}, xmm2/m128`       | (AVX512VL AND AVX512F) OR AVX10.1 | Convert eight packed FP16 values in xmm2/m128 to packed single precision floating-point values in ymm1 subject to writemask k1.   |
| `EVEX.512.66.0F38.W0 13 /r` | `VCVTPH2PS zmm1 {k1}{z}, ymm2/m256 {sae}` | AVX512F OR AVX10.1                | Convert sixteen packed FP16 values in ymm2/m256 to packed single precision floating-point values in zmm1 subject to writemask k1. |

The entry's description calls the FP16 source "half precision (16-bits) floating-point values", the
H. The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are valid and
the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L90506)
lowers a widening `f16` to `f32` cast to it when the target has F16C. Every `f16` is exactly
representable as an `f32`:

```zig
@as(f32, @as(f16, 65504))
```

The example's 65504, the largest `f16`, field by field in hex and binary, bit 0 on the right:

```
                  sign  exponent  fraction
f16 7bff             0     11110  1111111111
f32 477fe000         0  10001110  1111111111 0000000000000
```

The exponent 11110 is 30 with the `f16` bias of 15, and 10001110 is 142 with the `f32` bias of 127:
both scale by 2^15. The 10 fraction bits move to the top of the 23-bit field, and the 13 bits below
them are zero.

## Related

- [`vcvtps2ph`](vcvtps2ph.md) -- converts the other way, rounding.
- [`cvtps2pd`](cvtps2pd.md) -- widens single precision to double precision.
