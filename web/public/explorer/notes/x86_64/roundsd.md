# `roundsd` -- **Round** **S**calar **D**ouble Precision Floating-Point Values

[ROUNDSD -- Round Scalar Double Precision Floating-Point Values](sdm/roundsd.md)

## Opcodes

| Opcode              | Instruction                    | CPUID  | Description                                                                                                                                   |
| ------------------- | ------------------------------ | ------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 0B /r ib` | `ROUNDSD xmm1, xmm2/m64, imm8` | SSE4_1 | Round the low packed double precision floating-point value in xmm2/m64 and place the result in xmm1. The rounding mode is determined by imm8. |

Bits 1:0 of the immediate pick the rounding mode (to nearest even, down, up, toward zero); when bit
2 is set, MXCSR.RC picks it. The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L77890)
lowers `@floor`, `@ceil` and `@trunc` to it with the mode down, up and toward zero:

```zig
@ceil(@as(f64, -1.5))
```

For `roundsd xmm1, xmm2, 0Ah` (bits 3:0 are 1010b: round up, the mode `@ceil` gets) with that
value in lane 0:

```
lane             1     0
xmm1            a1    a0
xmm2            b1  -1.5
            ------------
xmm1            a1    -1
```

Only lane 0 is rounded; lane 1 of `xmm1` stays as it was.

## Related

- [`vroundsd`](vroundsd.md) -- the VEX form.
- [`roundpd`](roundpd.md) -- rounds both elements.
- [`roundss`](roundss.md) -- the single precision version.
- [`cvttsd2si`](cvttsd2si.md) -- converts to an integer, truncating.
