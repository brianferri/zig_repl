# `roundss` -- **Round** **S**calar **S**ingle Precision Floating-Point Values

[ROUNDSS -- Round Scalar Single Precision Floating-Point Values](sdm/roundss.md)

## Opcodes

| Opcode              | Instruction                    | CPUID  | Description                                                                                                                                   |
| ------------------- | ------------------------------ | ------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 0A /r ib` | `ROUNDSS xmm1, xmm2/m32, imm8` | SSE4_1 | Round the low packed single precision floating-point value in xmm2/m32 and place the result in xmm1. The rounding mode is determined by imm8. |

Bits 1:0 of the immediate pick the rounding mode (to nearest even, down, up, toward zero); when bit
2 is set, MXCSR.RC picks it. The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L77890)
lowers `@floor`, `@ceil` and `@trunc` to it with the mode down, up and toward zero:

```zig
@floor(@as(f32, -1.5))
```

For `roundss xmm1, xmm2, 09h` (bits 3:0 are 1001b: round down, the mode `@floor` gets) with that
value in lane 0:

```
lane             3     2     1     0
xmm1            a3    a2    a1    a0
xmm2            b3    b2    b1  -1.5
            ------------------------
xmm1            a3    a2    a1    -2
```

Only lane 0 is rounded; lanes 1 to 3 of `xmm1` stay as they were.

## Related

- [`vroundss`](vroundss.md) -- the VEX form.
- [`roundps`](roundps.md) -- rounds all four elements.
- [`roundsd`](roundsd.md) -- the double precision version.
- [`cvttss2si`](cvttss2si.md) -- converts to an integer, truncating.
