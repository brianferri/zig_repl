# `vpsrldq` -- **V**EX-Encoded **P**acked **S**hift **R**ight **L**ogical of the **D**ouble **Q**uadword

[PSRLDQ -- Shift Double Quadword Right Logical](sdm/psrldq.md)

## Opcodes

| Opcode                        | Instruction                     | CPUID                              | Description                                                                        |
| ----------------------------- | ------------------------------- | ---------------------------------- | ---------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 73 /3 ib`  | `VPSRLDQ xmm1, xmm2, imm8`      | AVX                                | Shift xmm2 right by imm8 bytes while shifting in 0s.                               |
| `VEX.256.66.0F.WIG 73 /3 ib`  | `VPSRLDQ ymm1, ymm2, imm8`      | AVX2                               | Shift ymm1 right by imm8 bytes while shifting in 0s.                               |
| `EVEX.128.66.0F.WIG 73 /3 ib` | `VPSRLDQ xmm1, xmm2/m128, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift xmm2/m128 right by imm8 bytes while shifting in 0s and store result in xmm1. |
| `EVEX.256.66.0F.WIG 73 /3 ib` | `VPSRLDQ ymm1, ymm2/m256, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift ymm2/m256 right by imm8 bytes while shifting in 0s and store result in ymm1. |
| `EVEX.512.66.0F.WIG 73 /3 ib` | `VPSRLDQ zmm1, zmm2/m512, imm8` | AVX512BW OR AVX10.1                | Shift zmm2/m512 right by imm8 bytes while shifting in 0s and store result in zmm1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives the rest except the `P`, which its title leaves out; the
sibling entry "PSRLW/PSRLD/PSRLQ -- Shift Packed Data Right Logical" spells it "Packed".

The count is in bytes, and the VEX.256 form shifts each 128-bit lane by it. For
`vpsrldq ymm1, ymm2, 3`, byte 0 on the right, each byte of `ymm2` set to its own index in hex:

```
ymm2 1f 1e 1d 1c 1b 1a 19 18 17 16 15 14 13 12 11 10 0f 0e 0d 0c 0b 0a 09 08 07 06 05 04 03 02 01 00
    ------------------------------------------------------------------------------------------------
ymm1 00 00 00 1f 1e 1d 1c 1b 1a 19 18 17 16 15 14 13 00 00 00 0f 0e 0d 0c 0b 0a 09 08 07 06 05 04 03
```

Each lane moves 3 bytes down on its own: the bytes containing 10, 11 and 12 leave the high lane and
are dropped, and the top 3 bytes of each lane fill with zeros. A count above 15 clears both lanes.

## Related

- [`psrldq`](psrldq.md) -- the legacy SSE2 form.
- [`vpslldq`](vpslldq.md) -- shifts left.
- [`vpsrlq`](vpsrlq.md) -- shifts each quadword right by a bit count.
