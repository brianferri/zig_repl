# `cvttss2si` -- **C**on**v**er**t** With **T**runcation **S**calar **S**ingle Precision Floating-Point Value to (**2**) **S**igned **I**nteger

[CVTTSS2SI -- Convert With Truncation Scalar Single Precision Floating-Point Value to Signed
Integer](sdm/cvttss2si.md)

## Opcodes

| Opcode              | Instruction               | CPUID | Description                                                                                                               |
| ------------------- | ------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F 2C /r`       | `CVTTSS2SI r32, xmm1/m32` | SSE   | Convert one single precision floating-point value from xmm1/m32 to one signed doubleword integer in r32 using truncation. |
| `F3 REX.W 0F 2C /r` | `CVTTSS2SI r64, xmm1/m32` | SSE   | Convert one single precision floating-point value from xmm1/m32 to one signed quadword integer in r64 using truncation.   |

The x86_64 backend lowers `@intFromFloat` from an `f32` to a 32-bit signed integer to this
instruction when SSE is available
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L105552)).
The truncation rounds toward zero, so -2.75 becomes -2:

```zig
@as(i32, @intFromFloat(@as(f32, -2.75)))
```

The example's -2.75 and three more values, each converted into `r32` on its own, one per column,
with [`cvtss2si`](cvtss2si.md) below for comparison, which rounds to nearest even under MXCSR's
reset value (1F80H):

```
case                        4            3            2            1
xmm1[31:0]         3000000000        -2.75         -1.5          2.5
                ----------------------------------------------------
cvttss2si r32     -2147483648           -2           -1            2
cvtss2si r32      -2147483648           -3           -2            2
```

Truncation drops the fraction, so -2.75 becomes -2 where rounding gives -3. 3000000000 is past the
largest doubleword, so both return the integer indefinite value 80000000H, -2147483648, when the
invalid exception is masked.

## Related

- [`vcvttss2si`](vcvttss2si.md) -- the VEX and EVEX forms.
- [`cvtss2si`](cvtss2si.md) -- the same conversion, rounding by MXCSR.
- [`cvtsi2ss`](cvtsi2ss.md) -- converts the other way.
- [`cvttsd2si`](cvttsd2si.md) -- converts from a double precision value.
