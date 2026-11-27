# `vroundpd` -- **V**EX-Encoded **Round** **P**acked **D**ouble Precision Floating-Point Values

[ROUNDPD -- Round Packed Double Precision Floating-Point Values](sdm/roundpd.md)

## Opcodes

| Opcode                         | Instruction                      | CPUID | Description                                                                                                                             |
| ------------------------------ | -------------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.WIG 09 /r ib` | `VROUNDPD xmm1, xmm2/m128, imm8` | AVX   | Round packed double precision floating-point values in xmm2/m128 and place the result in xmm1. The rounding mode is determined by imm8. |
| `VEX.256.66.0F3A.WIG 09 /r ib` | `VROUNDPD ymm1, ymm2/m256, imm8` | AVX   | Round packed double precision floating-point values in ymm2/m256 and place the result in ymm1. The rounding mode is determined by imm8. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vroundpd ymm1, ymm2, imm8`, lane 0 on the right, under each mode bits 3:0 of imm8 can pick
(bit 3 set, as the backend sets it):

```
lane                      3      2      1      0
ymm2                    2.5   -2.5   0.75  -0.25
                    ----------------------------
imm8 1000b nearest        2     -2      1     -0
imm8 1001b down           2     -3      0     -1
imm8 1010b up             3     -2      1     -0
imm8 1011b zero           2     -2      0     -0
```

The 256-bit form rounds all four lanes; the 128-bit form rounds two and zeroes the bits of the
destination above 127.

## Related

- [`roundpd`](roundpd.md) -- the legacy SSE4.1 form.
- [`vroundps`](vroundps.md) -- rounds single precision values.
- [`vroundsd`](vroundsd.md) -- rounds only the low element.
