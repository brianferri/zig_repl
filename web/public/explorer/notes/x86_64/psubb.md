# `psubb` -- **P**acked **Sub**tract of **B**yte Integers

[PSUBB/PSUBW/PSUBD -- Subtract Packed Integers](sdm/psubb.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                   |
| ------------- | ----------------------- | ----- | ----------------------------------------------------------------------------- |
| `NP 0F F8 /r` | `PSUBB mm, mm/m64`      | MMX   | Subtract packed byte integers in mm/m64 from packed byte integers in mm.      |
| `66 0F F8 /r` | `PSUBB xmm1, xmm2/m128` | SSE2  | Subtract packed byte integers in xmm2/m128 from packed byte integers in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Subtract packed byte integers" (Section 5.4.3).

Each byte stores only its low 8 bits, so every lane wraps around the way `-%` does. On a target
with SSE2, the x86 backend emits the `xmm` form for `-%` on a vector of bytes of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L13230));
a target with AVX gets [`vpsubb`](vpsubb.md), whose case comes first
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L13215)):

```zig
@as(@Vector(4, u8), .{ 5, 1, 2, 3 }) -% @as(@Vector(4, u8), .{ 10, 1, 1, 1 })
```

Lane by lane, lane 0 on the right:

```
lane             3     2     1     0
a                3     2     1     5
b                1     1     1    10
        ----------------------------
a -% b           2     1     0   251
```

Lane 0 is 5 - 10 = -5, and -5 mod 256 = 251. The borrow out of lane 0 doesn't reach lane 1.

## Related

- [`vpsubb`](vpsubb.md) -- the VEX and EVEX forms.
- [`psubw`](psubw.md), [`psubd`](psubd.md), [`psubq`](psubq.md) -- subtract words, doublewords,
  quadwords.
- [`psubsb`](psubsb.md) -- subtracts with signed saturation.
- [`psubusb`](psubusb.md) -- subtracts with unsigned saturation.
- [`paddb`](paddb.md) -- adds.
