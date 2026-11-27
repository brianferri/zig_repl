# `vandnpd` -- **V**EX-Encoded Bitwise Logical **AND** **N**OT of **P**acked **D**ouble Precision Floating-Point Values

[ANDNPD -- Bitwise Logical AND NOT of Packed Double Precision Floating-Point Values](sdm/andnpd.md)

## Opcodes

| Opcode                    | Instruction                                     | CPUID                              | Description                                                                                                                                |
| ------------------------- | ----------------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F 55 /r`     | `VANDNPD xmm1, xmm2, xmm3/m128`                 | AVX                                | Return the bitwise logical AND NOT of packed double precision floating-point values in xmm2 and xmm3/mem.                                  |
| `VEX.256.66.0F 55/r`      | `VANDNPD ymm1, ymm2, ymm3/m256`                 | AVX                                | Return the bitwise logical AND NOT of packed double precision floating-point values in ymm2 and ymm3/mem.                                  |
| `EVEX.128.66.0F.W1 55 /r` | `VANDNPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical AND NOT of packed double precision floating-point values in xmm2 and xmm3/m128/m64bcst subject to writemask k1. |
| `EVEX.256.66.0F.W1 55 /r` | `VANDNPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical AND NOT of packed double precision floating-point values in ymm2 and ymm3/m256/m64bcst subject to writemask k1. |
| `EVEX.512.66.0F.W1 55 /r` | `VANDNPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512DQ OR AVX10.1                | Return the bitwise logical AND NOT of packed double precision floating-point values in zmm2 and zmm3/m512/m64bcst subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The SDM's Operation section inverts the first source and ANDs it with the second:
`DEST[63:0] := (NOT(SRC1[63:0])) BITWISE AND SRC2[63:0]`.

For `vandnpd ymm1, ymm2, ymm3` with only the sign bit set in each lane of `ymm2`, the register
rows in hex and the `(value)` rows giving the double precision values they encode, lane 0 on the
right:

```
lane                            3                 2                 1                 0
ymm2             8000000000000000  8000000000000000  8000000000000000  8000000000000000
NOT ymm2         7fffffffffffffff  7fffffffffffffff  7fffffffffffffff  7fffffffffffffff
ymm3             4008000000000000  bfe0000000000000  4000000000000000  bff8000000000000
ymm3 (value)                    3              -0.5                 2              -1.5
               ------------------------------------------------------------------------
ymm1             4008000000000000  3fe0000000000000  4000000000000000  3ff8000000000000
ymm1 (value)                    3               0.5                 2               1.5
```

The inverted sign mask clears each sign bit of `ymm3`; `ymm2` itself stays as it was.

## Related

- [`andnpd`](andnpd.md) -- the legacy SSE2 form.
- [`vandpd`](vandpd.md) -- ANDs the two sources as they are.
- [`vandnps`](vandnps.md) -- the single precision form.
- [`vpandn`](vpandn.md) -- the integer form.
