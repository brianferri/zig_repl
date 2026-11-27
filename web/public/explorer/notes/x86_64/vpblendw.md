# `vpblendw` -- **V**EX-Encoded **P**acked **Blend** of **W**ords

[PBLENDW -- Blend Packed Words](sdm/pblendw.md)

## Opcodes

| Opcode                         | Instruction                            | CPUID | Description                                                                                      |
| ------------------------------ | -------------------------------------- | ----- | ------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F3A.WIG 0E /r ib` | `VPBLENDW xmm1, xmm2, xmm3/m128, imm8` | AVX   | Select words from xmm2 and xmm3/m128 from mask specified in imm8 and store the values into xmm1. |
| `VEX.256.66.0F3A.WIG 0E /r ib` | `VPBLENDW ymm1, ymm2, ymm3/m256, imm8` | AVX2  | Select words from ymm2 and ymm3/m256 from mask specified in imm8 and store the values into ymm1. |

The entry title names the instruction ("Blend Packed Words", reordered here to follow the letters),
and the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the operands are
valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit `i` of the immediate picks word `i` of each 128-bit half: 1 takes it from the third operand,
0 from the second. For `vpblendw ymm1, ymm2, ymm3, 0x96`, imm8 = 10010110 in binary, word 0 on
the right:

```
lane           15   14   13   12   11   10    9    8    7    6    5    4    3    2    1    0
ymm2          a15  a14  a13  a12  a11  a10   a9   a8   a7   a6   a5   a4   a3   a2   a1   a0
ymm3          b15  b14  b13  b12  b11  b10   b9   b8   b7   b6   b5   b4   b3   b2   b1   b0
imm8 bit        1    0    0    1    0    1    1    0    1    0    0    1    0    1    1    0
            --------------------------------------------------------------------------------
ymm1          b15  a14  a13  b12  a11  b10   b9   a8   b7   a6   a5   b4   a3   b2   b1   a0
```

The eight bits serve both halves: words 8 to 15 follow the same pattern as words 0 to 7.

## Related

- [`pblendw`](pblendw.md) -- the legacy SSE4.1 form.
- [`vpblendvb`](vpblendvb.md) -- blends bytes under a mask held in a register.
- [`vpblendd`](vpblendd.md) -- blends doublewords under an immediate mask.
- [`vblendps`](vblendps.md) -- blends single precision values under an immediate mask.
