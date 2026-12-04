# `vpslldq` -- **V**EX-Encoded **P**acked **S**hift **L**eft **L**ogical of the **D**ouble **Q**uadword

[PSLLDQ -- Shift Double Quadword Left Logical](sdm/pslldq.md)

## Opcodes

| Opcode                        | Instruction                     | CPUID                              | Description                                                                       |
| ----------------------------- | ------------------------------- | ---------------------------------- | --------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 73 /7 ib`  | `VPSLLDQ xmm1, xmm2, imm8`      | AVX                                | Shift xmm2 left by imm8 bytes while shifting in 0s and store result in xmm1.      |
| `VEX.256.66.0F.WIG 73 /7 ib`  | `VPSLLDQ ymm1, ymm2, imm8`      | AVX2                               | Shift ymm2 left by imm8 bytes while shifting in 0s and store result in ymm1.      |
| `EVEX.128.66.0F.WIG 73 /7 ib` | `VPSLLDQ xmm1,xmm2/ m128, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift xmm2/m128 left by imm8 bytes while shifting in 0s and store result in xmm1. |
| `EVEX.256.66.0F.WIG 73 /7 ib` | `VPSLLDQ ymm1, ymm2/m256, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift ymm2/m256 left by imm8 bytes while shifting in 0s and store result in ymm1. |
| `EVEX.512.66.0F.WIG 73 /7 ib` | `VPSLLDQ zmm1, zmm2/m512, imm8` | AVX512BW OR AVX10.1                | Shift zmm2/m512 left by imm8 bytes while shifting in 0s and store result in zmm1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives the rest except the `P`, which its title leaves out; the
sibling entry "PSLLW/PSLLD/PSLLQ -- Shift Packed Data Left Logical" spells it "Packed".

The count is in bytes, and the entry's Description says the count "applies to both the low and
high 128-bit lanes" of the VEX.256 form.

For `vpslldq ymm1, ymm2, 3`, byte 0 on the right, each byte of `ymm2` set to its own index in
hex:

```
ymm2 1f 1e 1d 1c 1b 1a 19 18 17 16 15 14 13 12 11 10 0f 0e 0d 0c 0b 0a 09 08 07 06 05 04 03 02 01 00
    ------------------------------------------------------------------------------------------------
ymm1 1c 1b 1a 19 18 17 16 15 14 13 12 11 10 00 00 00 0c 0b 0a 09 08 07 06 05 04 03 02 01 00 00 00 00
```

Each 128-bit lane moves 3 bytes up on its own: the bytes containing 0d, 0e and 0f leave the low lane
and are dropped, and the bottom 3 bytes of each lane fill with zeros. A count above 15 clears both
lanes.

## Related

- [`pslldq`](pslldq.md) -- the legacy SSE2 form.
- [`vpsrldq`](vpsrldq.md) -- shifts right.
- [`vpsllq`](vpsllq.md) -- shifts each quadword left by a bit count.
