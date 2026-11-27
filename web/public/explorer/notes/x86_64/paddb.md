# `paddb` -- **P**acked **Add** of **B**yte Integers

[PADDB/PADDW/PADDD/PADDQ -- Add Packed Integers](sdm/paddb.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                       |
| ------------- | ----------------------- | ----- | ------------------------------------------------- |
| `NP 0F FC /r` | `PADDB mm, mm/m64`      | MMX   | Add packed byte integers from mm/m64 and mm.      |
| `66 0F FC /r` | `PADDB xmm1, xmm2/m128` | SSE2  | Add packed byte integers from xmm2/m128 and xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Add packed byte integers" (Section 5.4.3).

Each byte stores only its low 8 bits, so every lane wraps around the way `+%` does. On a target
with SSE2, the x86 backend emits the `xmm` form for `+%` on a vector of bytes of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L2595));
a target with AVX gets [`vpaddb`](vpaddb.md), whose case comes first
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L2579)):

```zig
@as(@Vector(4, u8), .{ 250, 1, 2, 3 }) +% @as(@Vector(4, u8), .{ 10, 1, 1, 1 })
```

Lane by lane, lane 0 on the right:

```
lane             3     2     1     0
a                3     2     1   250
b                1     1     1    10
            ------------------------
a +% b           4     3     2     4
```

Lane 0 is 250 + 10 = 260, and 260 mod 256 = 4. The carry out of lane 0 is dropped and never
reaches lane 1: each lane adds on its own.

## Related

- [`vpaddb`](vpaddb.md) -- the VEX and EVEX forms.
- [`paddw`](paddw.md), [`paddd`](paddd.md), [`paddq`](paddq.md) -- add words, doublewords,
  quadwords.
- [`paddsb`](paddsb.md) -- adds with signed saturation.
- [`paddusb`](paddusb.md) -- adds with unsigned saturation.
- [`psubb`](psubb.md) -- subtracts.
