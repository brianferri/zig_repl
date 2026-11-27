# `paddsw` -- **P**acked **Add** with Signed **S**aturation of **W**ord Integers

[PADDSB/PADDSW -- Add Packed Signed Integers with Signed Saturation](sdm/paddsb.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                       |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------- |
| `NP 0F ED /r` | `PADDSW mm, mm/m64`      | MMX   | Add packed signed word integers from mm/m64 and mm and saturate the results.      |
| `66 0F ED /r` | `PADDSW xmm1, xmm2/m128` | SSE2  | Add packed signed word integers from xmm2/m128 and xmm1 and saturate the results. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Add packed signed word integers with signed saturation" (Section 5.4.3).

A sum above 7FFFH stores 7FFFH and a sum below 8000H stores 8000H, the way `+|` clamps an `i16`.
On a target with SSE2, the x86 backend emits the `xmm` form for `+|` on a vector of `i16` of up
to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L7077));
a target with AVX gets [`vpaddsw`](vpaddsw.md), whose case comes first. The `mm` case before both
requires the `mmx` feature, which the backend treats as unavailable
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L181824)):

```zig
@as(@Vector(4, i16), .{ 32760, -32760, 1, -1 }) +| @as(@Vector(4, i16), .{ 10, -10, 1, -1 })
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                 -1       1  -32760   32760
b                 -1       1     -10      10
        ------------------------------------
a + b             -2       2  -32770   32770
a +| b            -2       2  -32768   32767
```

32770 and -32770 don't fit in a word, so lanes 0 and 1 clamp to 32767 and -32768.

## Related

- [`vpaddsw`](vpaddsw.md) -- the VEX and EVEX forms.
- [`paddsb`](paddsb.md) -- adds signed bytes.
- [`paddusw`](paddusw.md) -- the unsigned counterpart.
- [`paddw`](paddw.md) -- adds with wraparound.
- [`psubsw`](psubsw.md) -- subtracts with signed saturation.
