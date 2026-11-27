# `vaddsubpd` -- **V**EX-Encoded **Add**/**Sub**tract of **P**acked **D**ouble Precision Floating-Point Values

[ADDSUBPD -- Packed Double Precision Floating-Point Add/Subtract](sdm/addsubpd.md)

## Opcodes

| Opcode                    | Instruction                       | CPUID | Description                                                                                                   |
| ------------------------- | --------------------------------- | ----- | ------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG D0 /r` | `VADDSUBPD xmm1, xmm2, xmm3/m128` | AVX   | Add/subtract packed double precision floating-point values from xmm3/mem to xmm2 and stores result in xmm1.   |
| `VEX.256.66.0F.WIG D0 /r` | `VADDSUBPD ymm1, ymm2, ymm3/m256` | AVX   | Add / subtract packed double precision floating-point values from ymm3/mem to ymm2 and stores result in ymm1. |

The entry title names the instruction, "Packed Double Precision Floating-Point Add/Subtract", with
the operation first in the mnemonic, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vaddsubpd ymm1, ymm2, ymm3`, lane 0 on the right, even-numbered lanes subtract and
odd-numbered lanes add:

```
lane            3    2    1    0
ymm2            8    6    4    2
op              +    -    +    -
ymm3            1  1.5    3  0.5
            --------------------
ymm1            9  4.5    7  1.5
```

## Related

- [`addsubpd`](addsubpd.md) -- the legacy SSE3 form.
- [`vaddsubps`](vaddsubps.md) -- the single precision form.
- [`vaddpd`](vaddpd.md) -- adds in every element.
- [`vsubpd`](vsubpd.md) -- subtracts in every element.
