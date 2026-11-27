# `paddw` -- **P**acked **Add** of **W**ord Integers

[PADDB/PADDW/PADDD/PADDQ -- Add Packed Integers](sdm/paddb.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                       |
| ------------- | ----------------------- | ----- | ------------------------------------------------- |
| `NP 0F FD /r` | `PADDW mm, mm/m64`      | MMX   | Add packed word integers from mm/m64 and mm.      |
| `66 0F FD /r` | `PADDW xmm1, xmm2/m128` | SSE2  | Add packed word integers from xmm2/m128 and xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Add packed word integers" (Section 5.4.3).

Each word stores only its low 16 bits, so every lane wraps around the way `+%` does. On a target
with SSE2, the x86 backend emits the `xmm` form for `+%` on a vector of words of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L2807));
a target with AVX gets [`vpaddw`](vpaddw.md), whose case comes first
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L2791)):

```zig
@as(@Vector(4, u16), .{ 65530, 1, 2, 3 }) +% @as(@Vector(4, u16), .{ 10, 1, 1, 1 })
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                  3       2       1   65530
b                  1       1       1      10
        ------------------------------------
a +% b             4       3       2       4
```

Lane 0 is 65530 + 10 = 65540, and 65540 mod 65536 = 4. The carry out of lane 0 doesn't reach lane 1.

## Related

- [`vpaddw`](vpaddw.md) -- the VEX and EVEX forms.
- [`paddb`](paddb.md), [`paddd`](paddd.md), [`paddq`](paddq.md) -- add bytes, doublewords,
  quadwords.
- [`paddsw`](paddsw.md) -- adds with signed saturation.
- [`paddusw`](paddusw.md) -- adds with unsigned saturation.
- [`psubw`](psubw.md) -- subtracts.
