# `vcvtps2ph` -- **V**EX **C**on**v**er**t** **P**acked **S**ingle to (**2**) **P**acked **H**alf

[VCVTPS2PH -- Convert Single Precision FP Value to 16-bit FP Value](sdm/vcvtps2ph.md)

## Opcodes

| Opcode                         | Instruction                                     | CPUID                             | Description                                                                                                                                                                  |
| ------------------------------ | ----------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 1D /r ib`  | `VCVTPS2PH xmm1/m64, xmm2, imm8`                | F16C                              | Convert four packed single precision floating-point values in xmm2 to packed half-precision (16-bit) floating-point values in xmm1/m64. Imm8 provides rounding controls.     |
| `VEX.256.66.0F3A.W0 1D /r ib`  | `VCVTPS2PH xmm1/m128, ymm2, imm8`               | F16C                              | Convert eight packed single precision floating-point values in ymm2 to packed half-precision (16-bit) floating-point values in xmm1/m128. Imm8 provides rounding controls.   |
| `EVEX.128.66.0F3A.W0 1D /r ib` | `VCVTPS2PH xmm1/m64 {k1}{z}, xmm2, imm8`        | (AVX512VL AND AVX512F) OR AVX10.1 | Convert four packed single-precision floating-point values in xmm2 to packed half-precision (16-bit) floating-point values in xmm1/m64. Imm8 provides rounding controls.     |
| `EVEX.256.66.0F3A.W0 1D /r ib` | `VCVTPS2PH xmm1/m128 {k1}{z}, ymm2, imm8`       | (AVX512VL AND AVX512F) OR AVX10.1 | Convert eight packed single-precision floating-point values in ymm2 to packed half-precision (16-bit) floating-point values in xmm1/m128. Imm8 provides rounding controls.   |
| `EVEX.512.66.0F3A.W0 1D /r ib` | `VCVTPS2PH ymm1/m256 {k1}{z}, zmm2 {sae}, imm8` | AVX512F OR AVX10.1                | Convert sixteen packed single-precision floating-point values in zmm2 to packed half-precision (16-bit) floating-point values in ymm1/m256. Imm8 provides rounding controls. |

The opcode-table descriptions call the results "half-precision (16-bit) floating-point values", the
H. The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are valid and
the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L88481)
lowers a narrowing `f32` to `f16` cast to it when the target has F16C. The result rounds to the
nearest `f16`, here dropping the low bit the `f32` holds:

```zig
@as(f16, @floatCast(@as(f32, 1.0009765625 + 0x1p-12)))
```

The
[backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L88494)
passes the
[default](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/bits.zig#L183)
rounding mode, imm8 = 4: bit 2 selects MXCSR's rounding control, and MXCSR's reset value (1F80H)
rounds to nearest even. The example's value, 1 + 2^-10 + 2^-12, field by field in hex and binary,
bit 0 on the right:

```
                  sign  exponent  fraction
f32 3f802800         0  01111111  0000000001 0100000000000
f16 3c01             0     01111  0000000001
```

The `f16` keeps the top 10 fraction bits. The 13 bits dropped, 0100000000000, are a quarter of the
last bit kept, below half of it, so rounding to nearest leaves 0000000001: 1 + 2^-10 = 1.0009765625.

## Related

- [`vcvtph2ps`](vcvtph2ps.md) -- converts the other way, exactly.
- [`cvtpd2ps`](cvtpd2ps.md) -- narrows double precision to single precision.
