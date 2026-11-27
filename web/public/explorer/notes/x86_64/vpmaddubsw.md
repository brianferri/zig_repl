# `vpmaddubsw` -- **V**EX-Encoded **P**acked **M**ultiply and **Add**, **U**nsigned by Signed **B**ytes to **S**aturated **W**ords

[PMADDUBSW -- Multiply and Add Packed Signed and Unsigned Bytes](sdm/pmaddubsw.md)

## Opcodes

| Opcode                       | Instruction                                | CPUID                              | Description                                                                                                                      |
| ---------------------------- | ------------------------------------------ | ---------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 04 /r`  | `VPMADDUBSW xmm1, xmm2, xmm3/m128`         | AVX                                | Multiply signed and unsigned bytes, add horizontal pair of signed words, pack saturated signed-words to xmm1.                    |
| `VEX.256.66.0F38.WIG 04 /r`  | `VPMADDUBSW ymm1, ymm2, ymm3/m256`         | AVX2                               | Multiply signed and unsigned bytes, add horizontal pair of signed words, pack saturated signed-words to ymm1.                    |
| `EVEX.128.66.0F38.WIG 04 /r` | `VPMADDUBSW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply signed and unsigned bytes, add horizontal pair of signed words, pack saturated signed-words to xmm1 under writemask k1. |
| `EVEX.256.66.0F38.WIG 04 /r` | `VPMADDUBSW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply signed and unsigned bytes, add horizontal pair of signed words, pack saturated signed-words to ymm1 under writemask k1. |
| `EVEX.512.66.0F38.WIG 04 /r` | `VPMADDUBSW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Multiply signed and unsigned bytes, add horizontal pair of signed words, pack saturated signed-words to zmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `SW` comes from the rows' "pack saturated signed-words".

The unsigned bytes come from the first source: "(V)PMADDUBSW multiplies vertically each unsigned
byte of the destination operand (first operand) with the corresponding signed byte of the source
operand (second operand), producing intermediate signed 16-bit integers."

In the VEX form the first source is `xmm2`. For `vpmaddubsw xmm1, xmm2, xmm3`, byte and word 0 on
the right, `xmm2` read as unsigned bytes and `xmm3` as signed bytes; each word of `xmm1` sits
under the pair of bytes it comes from:

```
xmm2      7    6    5    4    1    1  255  255  200    0    1   10    3    2  255  255
xmm3      1    1    1    1   -1    1 -128 -128    1   50  -10   10    2   -1  127  127
      --------------------------------------------------------------------------------
xmm1          13         9         0    -32768       200        90         4     32767
```

Word 0 is 255 x 127 + 255 x 127 = 64770, which clamps to 32767; word 4 is
255 x -128 + 255 x -128 = -65280, which clamps to -32768.

## Related

- [`pmaddubsw`](pmaddubsw.md) -- the legacy SSSE3 form.
- [`vpmaddwd`](vpmaddwd.md) -- multiplies signed words and adds pairs into doublewords.
