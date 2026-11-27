# `vpackuswb` -- **V**EX-Encoded **Pack** With **U**nsigned **S**aturation, **W**ords to **B**ytes

[PACKUSWB -- Pack With Unsigned Saturation](sdm/packuswb.md)

## Opcodes

| Opcode                     | Instruction                              | CPUID                              | Description                                                                                                                                                       |
| -------------------------- | ---------------------------------------- | ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 67 /r`  | `VPACKUSWB xmm1, xmm2, xmm3/m128`        | AVX                                | Converts 8 signed word integers from xmm2 and 8 signed word integers from xmm3/m128 into 16 unsigned byte integers in xmm1 using unsigned saturation.             |
| `VEX.256.66.0F.WIG 67 /r`  | `VPACKUSWB ymm1, ymm2, ymm3/m256`        | AVX2                               | Converts 16 signed word integers from ymm2 and 16signed word integers from ymm3/m256 into 32 unsigned byte integers in ymm1 using unsigned saturation.            |
| `EVEX.128.66.0F.WIG 67 /r` | `VPACKUSWB xmm1{k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Converts signed word integers from xmm2 and signed word integers from xmm3/m128 into unsigned byte integers in xmm1 using unsigned saturation under writemask k1. |
| `EVEX.256.66.0F.WIG 67 /r` | `VPACKUSWB ymm1{k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Converts signed word integers from ymm2 and signed word integers from ymm3/m256 into unsigned byte integers in ymm1 using unsigned saturation under writemask k1. |
| `EVEX.512.66.0F.WIG 67 /r` | `VPACKUSWB zmm1{k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Converts signed word integers from zmm2 and signed word integers from zmm3/m512 into unsigned byte integers in zmm1 using unsigned saturation under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `WB` comes from the rows' description: each "Converts ... signed word
integers ... into ... unsigned byte integers".

For `vpackuswb xmm1, xmm2, xmm3`, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2      -32768       300      -129      -128       128       127        -1         1
xmm3         -64        64      -100       100         5      -200     32767         0
      --------------------------------------------------------------------------------
xmm1      0   64    0  100    5    0  255    0    0  255    0    0  128  127    0    1
```

Bytes 0 to 7 come from xmm2 and bytes 8 to 15 from xmm3, each signed word clamped to 0..255: every
negative word becomes 0, and 300 and 32767 become 255. The 256-bit form packs each 128-bit half the
same way.

## Related

- [`packuswb`](packuswb.md) -- the legacy form.
- [`vpackusdw`](vpackusdw.md) -- packs doublewords into words.
- [`vpacksswb`](vpacksswb.md) -- packs words into bytes with signed saturation.
