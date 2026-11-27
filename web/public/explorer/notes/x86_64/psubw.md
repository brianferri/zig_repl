# `psubw` -- **P**acked **Sub**tract of **W**ord Integers

[PSUBB/PSUBW/PSUBD -- Subtract Packed Integers](sdm/psubb.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                   |
| ------------- | ----------------------- | ----- | ----------------------------------------------------------------------------- |
| `NP 0F F9 /r` | `PSUBW mm, mm/m64`      | MMX   | Subtract packed word integers in mm/m64 from packed word integers in mm.      |
| `66 0F F9 /r` | `PSUBW xmm1, xmm2/m128` | SSE2  | Subtract packed word integers in xmm2/m128 from packed word integers in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Subtract packed word integers" (Section 5.4.3).

Each word stores only its low 16 bits, so every lane wraps around the way `-%` does. On a target
with SSE2, the x86 backend emits the `xmm` form for `-%` on a vector of words of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L13439));
a target with AVX gets [`vpsubw`](vpsubw.md), whose case comes first
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L13424)):

```zig
@as(@Vector(4, u16), .{ 5, 1, 2, 3 }) -% @as(@Vector(4, u16), .{ 10, 1, 1, 1 })
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                  3       2       1       5
b                  1       1       1      10
        ------------------------------------
a -% b             2       1       0   65531
```

Lane 0 is 5 - 10 = -5, and -5 mod 65536 = 65531. The borrow out of lane 0 doesn't reach lane 1.

## Related

- [`vpsubw`](vpsubw.md) -- the VEX and EVEX forms.
- [`psubb`](psubb.md), [`psubd`](psubd.md), [`psubq`](psubq.md) -- subtract bytes, doublewords,
  quadwords.
- [`psubsw`](psubsw.md) -- subtracts with signed saturation.
- [`psubusw`](psubusw.md) -- subtracts with unsigned saturation.
- [`paddw`](paddw.md) -- adds.
