# `paddusb` -- **P**acked **Add** with **U**nsigned **S**aturation of **B**yte Integers

[PADDUSB/PADDUSW -- Add Packed Unsigned Integers With Unsigned Saturation](sdm/paddusb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                     |
| ------------- | ------------------------- | ----- | ------------------------------------------------------------------------------- |
| `NP 0F DC /r` | `PADDUSB mm, mm/m64`      | MMX   | Add packed unsigned byte integers from mm/m64 and mm and saturate the results.  |
| `66 0F DC /r` | `PADDUSB xmm1, xmm2/m128` | SSE2  | Add packed unsigned byte integers from xmm2/m128 and xmm1 saturate the results. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Add packed unsigned byte integers with unsigned saturation" (Section 5.4.3).

A sum above FFH stores FFH, the way `+|` clamps a `u8`. On a target with SSE2, the x86 backend
emits the `xmm` form for `+|` on a vector of `u8` of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L6889));
a target with AVX gets [`vpaddusb`](vpaddusb.md), whose case comes first. The `mm` case before
both requires the `mmx` feature, which the backend treats as unavailable
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L181824)):

```zig
@as(@Vector(4, u8), .{ 250, 1, 0, 255 }) +| @as(@Vector(4, u8), .{ 10, 1, 0, 1 })
```

Lane by lane, lane 0 on the right:

```
lane             3     2     1     0
a              255     0     1   250
b                1     0     1    10
        ----------------------------
a + b          256     0     2   260
a +| b         255     0     2   255
```

260 and 256 don't fit in a byte, so lanes 0 and 3 clamp to 255.

## Related

- [`vpaddusb`](vpaddusb.md) -- the VEX and EVEX forms.
- [`paddusw`](paddusw.md) -- adds unsigned words.
- [`paddsb`](paddsb.md) -- the signed counterpart.
- [`paddb`](paddb.md) -- adds with wraparound.
- [`psubusb`](psubusb.md) -- subtracts with unsigned saturation.
