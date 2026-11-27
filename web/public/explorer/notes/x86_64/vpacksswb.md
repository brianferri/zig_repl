# `vpacksswb` -- **V**EX-Encoded **Pack** With **S**igned **S**aturation, **W**ords to **B**ytes

[PACKSSWB/PACKSSDW -- Pack With Signed Saturation](sdm/packsswb.md)

## Opcodes

| Opcode                     | Instruction                               | CPUID                              | Description                                                                                                                                            |
| -------------------------- | ----------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG 63 /r`  | `VPACKSSWB xmm1,xmm2, xmm3/m128`          | AVX                                | Converts 8 packed signed word integers from xmm2 and from xmm3/m128 into 16 packed signed byte integers in xmm1 using signed saturation.               |
| `VEX.256.66.0F.WIG 63 /r`  | `VPACKSSWB ymm1, ymm2, ymm3/m256`         | AVX2                               | Converts 16 packed signed word integers from ymm2 and from ymm3/m256 into 32 packed signed byte integers in ymm1 using signed saturation.              |
| `EVEX.128.66.0F.WIG 63 /r` | `VPACKSSWB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Converts packed signed word integers from xmm2 and from xmm3/m128 into packed signed byte integers in xmm1 using signed saturation under writemask k1. |
| `EVEX.256.66.0F.WIG 63 /r` | `VPACKSSWB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Converts packed signed word integers from ymm2 and from ymm3/m256 into packed signed byte integers in ymm1 using signed saturation under writemask k1. |
| `EVEX.512.66.0F.WIG 63 /r` | `VPACKSSWB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Converts packed signed word integers from zmm2 and from zmm3/m512 into packed signed byte integers in zmm1 using signed saturation under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `WB` comes from the entry's Description: it "Converts packed signed word
integers into packed signed byte integers (PACKSSWB)".

For `vpacksswb xmm1, xmm2, xmm3`, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2      -32768       300      -129      -128       128       127        -1         1
xmm3         -64        64      -100       100         5      -200     32767         0
      --------------------------------------------------------------------------------
xmm1    -64   64 -100  100    5 -128  127    0 -128  127 -128 -128  127  127   -1    1
```

Bytes 0 to 7 come from xmm2 and bytes 8 to 15 from xmm3, each word clamped to -128..127: 128, 300
and 32767 become 127; -129, -200 and -32768 become -128. The 256-bit form packs each 128-bit half
the same way.

## Related

- [`packsswb`](packsswb.md) -- the legacy form.
- [`vpackssdw`](vpackssdw.md) -- packs doublewords into words.
- [`vpackuswb`](vpackuswb.md) -- packs words into bytes with unsigned saturation.
