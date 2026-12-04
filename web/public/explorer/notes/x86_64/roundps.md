# `roundps` -- **Round** **P**acked **S**ingle Precision Floating-Point Values

[ROUNDPS -- Round Packed Single Precision Floating-Point Values](sdm/roundps.md)

## Opcodes

| Opcode              | Instruction                     | CPUID  | Description                                                                                                                             |
| ------------------- | ------------------------------- | ------ | --------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 08 /r ib` | `ROUNDPS xmm1, xmm2/m128, imm8` | SSE4_1 | Round packed single precision floating-point values in xmm2/m128 and place the result in xmm1. The rounding mode is determined by imm8. |

Bits 1:0 of the immediate pick the rounding mode (to nearest even, down, up, toward zero); when bit
2 is set, MXCSR.RC picks it. The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L77890)
lowers `@floor`, `@ceil` and `@trunc` to it with the mode down, up and toward zero:

```zig
@trunc(@as(@Vector(4, f32), .{ -1.5, 1.5, 2.5, -0.5 }))
```

For `roundps xmm1, xmm2, imm8` on those values, lane 0 on the right, under each mode bits 3:0 of
imm8 can pick (bit 3 set, as the backend sets it):

```
lane                     3     2     1     0
xmm2                  -0.5   2.5   1.5  -1.5
                    ------------------------
imm8 1000b nearest      -0     2     2    -2
imm8 1001b down         -1     2     1    -2
imm8 1010b up           -0     3     2    -1
imm8 1011b zero         -0     2     1    -1
```

The `zero` row is the example's result. Only `nearest` sends the halfway values 1.5 and 2.5 to
the same even integer, and a negative value that rounds to zero preserves its sign.

## Related

- [`vroundps`](vroundps.md) -- the VEX form.
- [`roundss`](roundss.md) -- rounds the low element only.
- [`roundpd`](roundpd.md) -- the double precision version.
- [`cvtps2dq`](cvtps2dq.md) -- converts to integers.
