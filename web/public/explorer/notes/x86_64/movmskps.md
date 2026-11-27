# `movmskps` -- Extract Sign **M**a**sk** of **P**acked **S**ingle Precision Floating-Point Values

[MOVMSKPS -- Extract Packed Single Precision Floating-Point Sign Mask](sdm/movmskps.md)

## Opcodes

| Opcode        | Instruction         | CPUID | Description                                                                                            |
| ------------- | ------------------- | ----- | ------------------------------------------------------------------------------------------------------ |
| `NP 0F 50 /r` | `MOVMSKPS reg, xmm` | SSE   | Extract 4-bit sign mask from xmm and store in reg. The upper bits of r32 or r64 are filled with zeros. |

The name reads the SDM's title with "Sign Mask" moved up, where the mnemonic puts its `msk`. The
SDM doesn't spell out the `mov` in `movmskps`; its title calls the operation Extract.

For `movmskps eax, xmm0`, lane 0 on the right, with bit i of eax under lane i:

```
lane        3      2      1      0
xmm0     -0.0      3   -1.5      2
      ----------------------------
eax         1      0      1      0
```

Bit i of eax is the sign bit of lane i, and bits 31:4 are zeroed: eax = 1010b = 10. -0.0 has its
sign bit set.

## Related

- [`vmovmskps`](vmovmskps.md) -- the VEX form.
- [`movmskpd`](movmskpd.md) -- extracts the signs of packed double precision values.
- [`pmovmskb`](pmovmskb.md) -- extracts the top bit of each byte.
