# `pmullw` -- **P**acked **Mul**tiply and Store **L**ow Result of Signed **W**ord Integers

[PMULLW -- Multiply Packed Signed Integers and Store Low Result](sdm/pmullw.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                            |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------------------------- |
| `NP 0F D5 /r` | `PMULLW mm, mm/m64`      | MMX   | Multiply the packed signed word integers in mm1 register and mm2/m64, and store the low 16 bits of the results in mm1. |
| `66 0F D5 /r` | `PMULLW xmm1, xmm2/m128` | SSE2  | Multiply the packed signed word integers in xmm1 and xmm2/m128, and store the low 16 bits of the results in xmm1.      |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Multiply packed signed word integers and store low result" (Section 5.4.3).

The low 16 bits of a product are the same for signed and unsigned words, so they are the product
wrapped around the way `*%` does. On a target with SSE2, the x86 backend emits the `xmm` form for
`*%` on a vector of words of up to 16 bytes
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L26011));
a target with AVX gets [`vpmullw`](vpmullw.md), whose case comes first
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L25995)):

```zig
@as(@Vector(4, u16), .{ 300, 2, 3, 4 }) *% @as(@Vector(4, u16), .{ 300, 2, 3, 4 })
```

Lane by lane, lane 0 on the right:

```
lane                  3          2          1          0
a                     4          3          2        300
b                     4          3          2        300
        ------------------------------------------------
a * b                16          9          4      90000
a *% b               16          9          4      24464
```

Lane 0 is 300 x 300 = 90000 = 1 x 65536 + 24464, and the low 16 bits hold 24464; PMULHW stores
the 1.

## Related

- [`vpmullw`](vpmullw.md) -- the VEX and EVEX forms.
- [`pmulhw`](pmulhw.md) -- stores the high 16 bits.
- [`pmulld`](pmulld.md) -- multiplies doublewords, storing the low 32 bits.
