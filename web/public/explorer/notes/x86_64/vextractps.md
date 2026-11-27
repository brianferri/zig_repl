# `vextractps` -- **V**EX-Encoded **Extract** **P**acked **S**ingle Precision Floating-Point Value

[EXTRACTPS -- Extract Packed Floating-Point Values](sdm/extractps.md)

## Opcodes

| Opcode                          | Instruction                      | CPUID              | Description                                                                                                                                                                               |
| ------------------------------- | -------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.WIG 17 /r ib`  | `VEXTRACTPS reg/m32, xmm1, imm8` | AVX                | Extract one single precision floating-point value from xmm1 at the offset specified by imm8 and store the result in reg or m32. Zero extend the results in 64-bit register if applicable. |
| `EVEX.128.66.0F3A.WIG 17 /r ib` | `VEXTRACTPS reg/m32, xmm1, imm8` | AVX512F OR AVX10.1 | Extract one single precision floating-point value from xmm1 at the offset specified by imm8 and store the result in reg or m32. Zero extend the results in 64-bit register if applicable. |

The entry title names the instruction, its rows' description ("Extract one single precision
floating-point value") gives the `S`, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The low two bits of the immediate pick the element. For `vextractps reg, xmm1, 2` with a 32-bit
`reg`, element 0 on the right:

```
element        3   2   1   0
xmm1          a3  a2  a1  a0
            ----------------
r32                       a2
```

With a 64-bit `reg`, bits 63:32 are zeroed.

## Related

- [`extractps`](extractps.md) -- the legacy SSE4.1 form.
- [`vinsertps`](vinsertps.md) -- inserts a single precision value.
- [`vextractf128`](vextractf128.md) -- extracts 128 bits.
- [`vpextrd`](vpextrd.md) -- extracts a doubleword integer.
