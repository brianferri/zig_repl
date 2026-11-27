# `vpminuw` -- **V**EX-Encoded **P**acked **Min**imum of **U**nsigned **W**ord Integers

[PMINUB/PMINUW -- Minimum of Packed Unsigned Integers](sdm/pminub.md)

## Opcodes

| Opcode                  | Instruction                            | CPUID                              | Description                                                                                                              |
| ----------------------- | -------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F38 3A/r`  | `VPMINUW xmm1, xmm2, xmm3/m128`        | AVX                                | Compare packed unsigned word integers in xmm3/m128 and xmm2 and return packed minimum values in xmm1.                    |
| `VEX.256.66.0F38 3A/r`  | `VPMINUW ymm1, ymm2, ymm3/m256`        | AVX2                               | Compare packed unsigned word integers in ymm3/m256 and ymm2 and return packed minimum values in ymm1.                    |
| `EVEX.128.66.0F38 3A/r` | `VPMINUW xmm1{k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed unsigned word integers in xmm3/m128 and xmm2 and return packed minimum values in xmm1 under writemask k1. |
| `EVEX.256.66.0F38 3A/r` | `VPMINUW ymm1{k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed unsigned word integers in ymm3/m256 and ymm2 and return packed minimum values in ymm1 under writemask k1. |
| `EVEX.512.66.0F38 3A/r` | `VPMINUW zmm1{k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Compare packed unsigned word integers in zmm3/m512 and zmm2 and return packed minimum values in zmm1 under writemask k1. |

The entry title names the instruction ("Minimum of Packed Unsigned Integers", reordered here to
follow the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present
all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` comes from the rows' description: "Compare packed unsigned word
integers".

For `vpminuw xmm1, xmm2, xmm3`, word 0 on the right, values read as unsigned; the words are the
ones in the [`vpminsw`](vpminsw.md) figure:

```
xmm2       3 64536  1000     0 32767 32768     5 65535
xmm3       3 63536  2000     0 32768 32767 65531     1
      ------------------------------------------------
xmm1       3 63536  1000     0 32767 32767     5     1
```

Words 2 and 3 pick 32767 over 32768, the word `vpminsw` reads as -32768 and picks.

## Related

- [`pminuw`](pminuw.md) -- the legacy SSE4.1 form.
- [`vpminub`](vpminub.md), [`vpminud`](vpminud.md) -- the minimum of other unsigned element sizes.
- [`vpminsw`](vpminsw.md) -- the signed counterpart.
- [`vpmaxuw`](vpmaxuw.md) -- the maximum.
- [`vphminposuw`](vphminposuw.md) -- the minimum word across one register, with its index.
