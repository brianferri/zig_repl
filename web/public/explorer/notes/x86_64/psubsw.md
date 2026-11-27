# `psubsw` -- **P**acked **Sub**tract with Signed **S**aturation of **W**ord Integers

[PSUBSB/PSUBSW -- Subtract Packed Signed Integers With Signed Saturation](sdm/psubsb.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                      |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------------------- |
| `NP 0F E9 /r` | `PSUBSW mm, mm/m64`      | MMX   | Subtract signed packed words in mm/m64 from signed packed words in mm and saturate results.                      |
| `66 0F E9 /r` | `PSUBSW xmm1, xmm2/m128` | SSE2  | Subtract packed signed word integers in xmm2/m128 from packed signed word integers in xmm1 and saturate results. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Subtract packed signed word integers with signed saturation" (Section 5.4.3).

A difference above 7FFFH stores 7FFFH and a difference below 8000H stores 8000H, the way `-|`
clamps an `i16`. On a target with SSE2, the x86 backend emits the `xmm` form for `-|` on a vector
of `i16` of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L17260));
a target with AVX gets [`vpsubsw`](vpsubsw.md), whose case comes first. The `mm` case before both
requires the `mmx` feature, which the backend treats as unavailable
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L181824)):

```zig
@as(@Vector(4, i16), .{ -32760, 32760, 1, -1 }) -| @as(@Vector(4, i16), .{ 10, -10, 1, -1 })
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                 -1       1   32760  -32760
b                 -1       1     -10      10
        ------------------------------------
a - b              0       0   32770  -32770
a -| b             0       0   32767  -32768
```

-32770 and 32770 don't fit in a word, so lanes 0 and 1 clamp to -32768 and 32767.

## Related

- [`vpsubsw`](vpsubsw.md) -- the VEX and EVEX forms.
- [`psubsb`](psubsb.md) -- subtracts signed bytes.
- [`psubusw`](psubusw.md) -- the unsigned counterpart.
- [`psubw`](psubw.md) -- subtracts with wraparound.
- [`paddsw`](paddsw.md) -- adds with signed saturation.
