# `psubusb` -- **P**acked **Sub**tract with **U**nsigned **S**aturation of **B**yte Integers

[PSUBUSB/PSUBUSW -- Subtract Packed Unsigned Integers With Unsigned Saturation](sdm/psubusb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                                                         |
| ------------- | ------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------- |
| `NP 0F D8 /r` | `PSUBUSB mm, mm/m64`      | MMX   | Subtract unsigned packed bytes in mm/m64 from unsigned packed bytes in mm and saturate result.                      |
| `66 0F D8 /r` | `PSUBUSB xmm1, xmm2/m128` | SSE2  | Subtract packed unsigned byte integers in xmm2/m128 from packed unsigned byte integers in xmm1 and saturate result. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Subtract packed unsigned byte integers with unsigned saturation" (Section 5.4.3).

A difference below zero stores 00H, the way `-|` clamps a `u8`. On a target with SSE2, the x86
backend emits the `xmm` form for `-|` on a vector of `u8` of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L17200));
a target with AVX gets [`vpsubusb`](vpsubusb.md), whose case comes first. The `mm` case before
both requires the `mmx` feature, which the backend treats as unavailable
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L181824)):

```zig
@as(@Vector(4, u8), .{ 5, 1, 0, 255 }) -| @as(@Vector(4, u8), .{ 10, 1, 0, 1 })
```

Lane by lane, lane 0 on the right:

```
lane             3     2     1     0
a              255     0     1     5
b                1     0     1    10
        ----------------------------
a - b          254     0     0    -5
a -| b         254     0     0     0
```

-5 is below zero, so lane 0 clamps to 0.

## Related

- [`vpsubusb`](vpsubusb.md) -- the VEX and EVEX forms.
- [`psubusw`](psubusw.md) -- subtracts unsigned words.
- [`psubsb`](psubsb.md) -- the signed counterpart.
- [`psubb`](psubb.md) -- subtracts with wraparound.
- [`paddusb`](paddusb.md) -- adds with unsigned saturation.
