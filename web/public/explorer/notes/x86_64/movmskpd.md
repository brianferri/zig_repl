# `movmskpd` -- Extract Sign **M**a**sk** of **P**acked **D**ouble Precision Floating-Point Values

[MOVMSKPD -- Extract Packed Double Precision Floating-Point Sign Mask](sdm/movmskpd.md)

## Opcodes

| Opcode        | Instruction         | CPUID | Description                                                                                            |
| ------------- | ------------------- | ----- | ------------------------------------------------------------------------------------------------------ |
| `66 0F 50 /r` | `MOVMSKPD reg, xmm` | SSE2  | Extract 2-bit sign mask from xmm and store in reg. The upper bits of r32 or r64 are filled with zeros. |

The name puts the mask before the values, the reverse of the SDM's title, and the SDM doesn't
spell out the `mov`.

For `movmskpd eax, xmm0`, lane 0 on the right, with bit i of eax under lane i:

```
lane        1      0
xmm0     -2.5      4
      --------------
eax         1      0
```

Bit i of eax is the sign bit of lane i, and bits 31:2 are zeroed: eax = 10b = 2. Only bits 63 and
127 of xmm0 are read.

## Related

- [`vmovmskpd`](vmovmskpd.md) -- the VEX form.
- [`movmskps`](movmskps.md) -- extracts the sign mask of packed single precision values.
- [`pmovmskb`](pmovmskb.md) -- extracts the sign mask of packed bytes.
