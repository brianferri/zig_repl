# `vinsertps` -- **V**EX-Encoded **Insert** **P**acked **S**ingle Precision Floating-Point Value

[INSERTPS -- Insert Scalar Single Precision Floating-Point Value](sdm/insertps.md)

## Opcodes

| Opcode                         | Instruction                            | CPUID              | Description                                                                                                                                                                                                                                                 |
| ------------------------------ | -------------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.WIG 21 /r ib` | `VINSERTPS xmm1, xmm2, xmm3/m32, imm8` | AVX                | Insert a single precision floating-point value selected by imm8 from xmm3/m32 and merge with values in xmm2 at the specified destination element specified by imm8 and write out the result and zero out destination elements in xmm1 as indicated in imm8. |
| `EVEX.128.66.0F3A.W0 21 /r ib` | `VINSERTPS xmm1, xmm2, xmm3/m32, imm8` | AVX512F OR AVX10.1 | Insert a single precision floating-point value selected by imm8 from xmm3/m32 and merge with values in xmm2 at the specified destination element specified by imm8 and write out the result and zero out destination elements in xmm1 as indicated in imm8. |

The entry title names the instruction, and the SDM's operand type codes give the `PS`: "ps 128-bit
or 256-bit packed single precision floating-point data" (Volume 2D, section A.2.2, page A-3). The
`V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The immediate holds three fields: bits 7:6 pick the element of `xmm3`, bits 5:4 the lane it
replaces, and bits 3:0 the lanes set to zero afterward. For `vinsertps xmm1, xmm2, xmm3, 0x98`,
imm8 = 10 01 1000 in binary, lane 0 on the right:

```
lane           3   2   1   0
xmm2          a3  a2  a1  a0
xmm3          b3  b2  b1  b0
            ----------------
xmm1           0  a2  b2  a0
```

Element 2 of `xmm3` lands in lane 1, lane 3 is zeroed, lanes 0 and 2 come from `xmm2`, and bits
128 and up of the full register are zeroed.

## Related

- [`insertps`](insertps.md) -- the legacy SSE4.1 form.
- [`vextractps`](vextractps.md) -- extracts a single precision value.
- [`vinsertf128`](vinsertf128.md) -- inserts 128 bits.
- [`vpinsrd`](vpinsrd.md) -- inserts a doubleword integer.
