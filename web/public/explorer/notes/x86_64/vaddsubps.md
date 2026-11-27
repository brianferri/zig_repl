# `vaddsubps` -- **V**EX-Encoded **Add**/**Sub**tract of **P**acked **S**ingle Precision Floating-Point Values

[ADDSUBPS -- Packed Single Precision Floating-Point Add/Subtract](sdm/addsubps.md)

## Opcodes

| Opcode                    | Instruction                       | CPUID | Description                                                                                            |
| ------------------------- | --------------------------------- | ----- | ------------------------------------------------------------------------------------------------------ |
| `VEX.128.F2.0F.WIG D0 /r` | `VADDSUBPS xmm1, xmm2, xmm3/m128` | AVX   | Add/subtract single precision floating-point values from xmm3/mem to xmm2 and stores result in xmm1.   |
| `VEX.256.F2.0F.WIG D0 /r` | `VADDSUBPS ymm1, ymm2, ymm3/m256` | AVX   | Add / subtract single precision floating-point values from ymm3/mem to ymm2 and stores result in ymm1. |

The entry title names the instruction, "Packed Single Precision Floating-Point Add/Subtract", with
the operation first in the mnemonic, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vaddsubps ymm1, ymm2, ymm3`, lane 0 on the right, even-numbered lanes subtract and
odd-numbered lanes add:

```
lane              7      6      5      4      3      2      1      0
ymm2             16     14     12     10      8      6      4      2
op                +      -      +      -      +      -      +      -
ymm3              2   0.25      4    2.5      1    1.5      3    0.5
            --------------------------------------------------------
ymm1             18  13.75     16    7.5      9    4.5      7    1.5
```

## Related

- [`addsubps`](addsubps.md) -- the legacy SSE3 form.
- [`vaddsubpd`](vaddsubpd.md) -- the double precision form.
- [`vaddps`](vaddps.md) -- adds in every element.
- [`vsubps`](vsubps.md) -- subtracts in every element.
