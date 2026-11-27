# `psubsb` -- **P**acked **Sub**tract with Signed **S**aturation of **B**yte Integers

[PSUBSB/PSUBSW -- Subtract Packed Signed Integers With Signed Saturation](sdm/psubsb.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                      |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------------------- |
| `NP 0F E8 /r` | `PSUBSB mm, mm/m64`      | MMX   | Subtract signed packed bytes in mm/m64 from signed packed bytes in mm and saturate results.                      |
| `66 0F E8 /r` | `PSUBSB xmm1, xmm2/m128` | SSE2  | Subtract packed signed byte integers in xmm2/m128 from packed signed byte integers in xmm1 and saturate results. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Subtract packed signed byte integers with signed saturation" (Section 5.4.3).

A difference above 7FH stores 7FH and a difference below 80H stores 80H, the way `-|` clamps an
`i8`. On a target with SSE2, the x86 backend emits the `xmm` form for `-|` on a vector of `i8` of
up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L17010));
a target with AVX gets [`vpsubsb`](vpsubsb.md), whose case comes first. The `mm` case before both
requires the `mmx` feature, which the backend treats as unavailable
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L181824)):

```zig
@as(@Vector(4, i8), .{ -120, 120, 1, -1 }) -| @as(@Vector(4, i8), .{ 10, -10, 1, -1 })
```

Lane by lane, lane 0 on the right:

```
lane             3     2     1     0
a               -1     1   120  -120
b               -1     1   -10    10
        ----------------------------
a - b            0     0   130  -130
a -| b           0     0   127  -128
```

-130 and 130 don't fit in a byte, so lanes 0 and 1 clamp to -128 and 127.

## Related

- [`vpsubsb`](vpsubsb.md) -- the VEX and EVEX forms.
- [`psubsw`](psubsw.md) -- subtracts signed words.
- [`psubusb`](psubusb.md) -- the unsigned counterpart.
- [`psubb`](psubb.md) -- subtracts with wraparound.
- [`paddsb`](paddsb.md) -- adds with signed saturation.
