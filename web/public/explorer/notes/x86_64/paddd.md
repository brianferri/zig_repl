# `paddd` -- **P**acked **Add** of **D**oubleword Integers

[PADDB/PADDW/PADDD/PADDQ -- Add Packed Integers](sdm/paddb.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                             |
| ------------- | ----------------------- | ----- | ------------------------------------------------------- |
| `NP 0F FE /r` | `PADDD mm, mm/m64`      | MMX   | Add packed doubleword integers from mm/m64 and mm.      |
| `66 0F FE /r` | `PADDD xmm1, xmm2/m128` | SSE2  | Add packed doubleword integers from xmm2/m128 and xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Add packed doubleword integers" (Section 5.4.3).

Each doubleword stores only its low 32 bits, so every lane wraps around the way `+%` does. On a
target with SSE2, the x86 backend emits the `xmm` form for `+%` on a vector of doublewords of up
to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L2986));
a target with AVX gets [`vpaddd`](vpaddd.md), whose case comes first
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L2970)):

```zig
@as(@Vector(4, u32), .{ 0xffff_fffa, 1, 2, 3 }) +% @as(@Vector(4, u32), .{ 10, 1, 1, 1 })
```

Lane by lane, lane 0 on the right:

```
lane                   3           2           1           0
a                      3           2           1  4294967290
b                      1           1           1          10
        ----------------------------------------------------
a +% b                 4           3           2           4
```

Lane 0 is 4294967290 + 10 = 4294967300, and 4294967300 mod 2^32 = 4. The carry out of lane 0 doesn't
reach lane 1.

## Related

- [`vpaddd`](vpaddd.md) -- the VEX and EVEX forms.
- [`paddb`](paddb.md), [`paddw`](paddw.md), [`paddq`](paddq.md) -- add bytes, words, quadwords.
- [`psubd`](psubd.md) -- subtracts.
