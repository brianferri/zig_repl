# `vpshufb` -- **V**EX-Encoded **P**acked **Shuf**fle **B**ytes

[PSHUFB -- Packed Shuffle Bytes](sdm/pshufb.md)

## Opcodes

| Opcode                       | Instruction                             | CPUID                              | Description                                                                               |
| ---------------------------- | --------------------------------------- | ---------------------------------- | ----------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 00 /r`  | `VPSHUFB xmm1, xmm2, xmm3/m128`         | AVX                                | Shuffle bytes from xmm2 into xmm1 according to contents of xmm3/m128.                     |
| `VEX.256.66.0F38.WIG 00 /r`  | `VPSHUFB ymm1, ymm2, ymm3/m256`         | AVX2                               | Shuffle bytes from ymm2 into ymm1 according to contents of ymm3/m256.                     |
| `EVEX.128.66.0F38.WIG 00 /r` | `VPSHUFB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shuffle bytes from xmm2 into xmm1 according to contents of xmm3/m128 under write mask k1. |
| `EVEX.256.66.0F38.WIG 00 /r` | `VPSHUFB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shuffle bytes from ymm2 into ymm1 according to contents of ymm3/m256 under write mask k1. |
| `EVEX.512.66.0F38.WIG 00 /r` | `VPSHUFB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Shuffle bytes from zmm2 into zmm1 according to contents of zmm3/m512 under write mask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vpshufb ymm1, ymm2, ymm3`, byte 0 on the right, the bytes of `ymm3` (in hex) control the
result bytes above them, the high 16 bytes first:

```
byte    31  30  29  28  27  26  25  24  23  22  21  20  19  18  17  16
ymm2   a31 a30 a29 a28 a27 a26 a25 a24 a23 a22 a21 a20 a19 a18 a17 a16
ymm3    00  01  02  03  04  05  06  07  80  80  0a  0b  0c  0d  0e  0f
      ----------------------------------------------------------------
ymm1   a16 a17 a18 a19 a20 a21 a22 a23   0   0 a26 a27 a28 a29 a30 a31

byte    15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
ymm2   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
ymm3    00  01  02  03  04  05  06  07  08  09  0a  0b  0c  0d  0e  0f
      ----------------------------------------------------------------
ymm1    a0  a1  a2  a3  a4  a5  a6  a7  a8  a9 a10 a11 a12 a13 a14 a15
```

Each index picks within its own 128-bit half: `00` is a0 in the low half and a16 in the high
half. A control byte with bit 7 set writes zero.

## Related

- [`pshufb`](pshufb.md) -- the legacy SSSE3 form.
- [`vpshufd`](vpshufd.md) -- shuffles doublewords by an immediate.
- [`vpalignr`](vpalignr.md) -- extracts bytes from the concatenation of two operands.
