# `paddusw` -- **P**acked **Add** with **U**nsigned **S**aturation of **W**ord Integers

[PADDUSB/PADDUSW -- Add Packed Unsigned Integers With Unsigned Saturation](sdm/paddusb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                        |
| ------------- | ------------------------- | ----- | ---------------------------------------------------------------------------------- |
| `NP 0F DD /r` | `PADDUSW mm, mm/m64`      | MMX   | Add packed unsigned word integers from mm/m64 and mm and saturate the results.     |
| `66 0F DD /r` | `PADDUSW xmm1, xmm2/m128` | SSE2  | Add packed unsigned word integers from xmm2/m128 to xmm1 and saturate the results. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Add packed unsigned word integers with unsigned saturation" (Section 5.4.3).

A sum above FFFFH stores FFFFH, the way `+|` clamps a `u16`. On a target with SSE2, the x86
backend emits the `xmm` form for `+|` on a vector of `u16` of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L7273));
a target with AVX gets [`vpaddusw`](vpaddusw.md), whose case comes first. The `mm` case before
both requires the `mmx` feature, which the backend treats as unavailable
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L181824)):

```zig
@as(@Vector(4, u16), .{ 65530, 1, 0, 65535 }) +| @as(@Vector(4, u16), .{ 10, 1, 0, 1 })
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a              65535       0       1   65530
b                  1       0       1      10
        ------------------------------------
a + b          65536       0       2   65540
a +| b         65535       0       2   65535
```

65540 and 65536 don't fit in a word, so lanes 0 and 3 clamp to 65535.

## Related

- [`vpaddusw`](vpaddusw.md) -- the VEX and EVEX forms.
- [`paddusb`](paddusb.md) -- adds unsigned bytes.
- [`paddsw`](paddsw.md) -- the signed counterpart.
- [`paddw`](paddw.md) -- adds with wraparound.
- [`psubusw`](psubusw.md) -- subtracts with unsigned saturation.
