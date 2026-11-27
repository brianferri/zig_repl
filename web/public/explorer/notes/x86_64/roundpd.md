# `roundpd` -- **Round** **P**acked **D**ouble Precision Floating-Point Values

[ROUNDPD -- Round Packed Double Precision Floating-Point Values](sdm/roundpd.md)

## Opcodes

| Opcode              | Instruction                     | CPUID  | Description                                                                                                                             |
| ------------------- | ------------------------------- | ------ | --------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 09 /r ib` | `ROUNDPD xmm1, xmm2/m128, imm8` | SSE4_1 | Round packed double precision floating-point values in xmm2/m128 and place the result in xmm1. The rounding mode is determined by imm8. |

Bits 1:0 of the immediate pick the rounding mode (to nearest even, down, up, toward zero); when bit
2 is set, MXCSR.RC picks it. The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L77890)
lowers `@floor`, `@ceil` and `@trunc` to it with the mode down, up and toward zero:

```zig
@floor(@as(@Vector(2, f64), .{ -1.5, 1.5 }))
```

For `roundpd xmm1, xmm2, imm8` on those values, lane 0 on the right, under each mode bits 3:0 of
imm8 can pick (bit 3 set, as the backend sets it):

```
lane                     1     0
xmm2                   1.5  -1.5
                    ------------
imm8 1000b nearest       2    -2
imm8 1001b down          1    -2
imm8 1010b up            2    -1
imm8 1011b zero          1    -1
```

The `down` row is the example's result.

## Related

- [`vroundpd`](vroundpd.md) -- the VEX form.
- [`roundsd`](roundsd.md) -- rounds the low element only.
- [`roundps`](roundps.md) -- the single precision version.
- [`cvtpd2dq`](cvtpd2dq.md) -- converts to integers.
