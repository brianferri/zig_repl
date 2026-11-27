# `vminss` -- **V**EX-Encoded Return **Min**imum **S**calar **S**ingle Precision Floating-Point Value

[MINSS -- Return Minimum Scalar Single Precision Floating-Point Value](sdm/minss.md)

## Opcodes

| Opcode                     | Instruction                                | CPUID              | Description                                                                                |
| -------------------------- | ------------------------------------------ | ------------------ | ------------------------------------------------------------------------------------------ |
| `VEX.LIG.F3.0F.WIG 5D /r`  | `VMINSS xmm1,xmm2, xmm3/m32`               | AVX                | Return the minimum scalar single precision floating-point value between xmm3/m32 and xmm2. |
| `EVEX.LLIG.F3.0F.W0 5D /r` | `VMINSS xmm1 {k1}{z}, xmm2, xmm3/m32{sae}` | AVX512F OR AVX10.1 | Return the minimum scalar single precision floating-point value between xmm3/m32 and xmm2. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vminss xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             3     2     1     0
xmm2             6     5     4     2
xmm3             0     0     0     3
            ------------------------
xmm1             6     5     4     2
```

Lane 0 is the smaller value, lanes 1 to 3 are copied from `xmm2`, and the destination register's
bits above 127 are zeroed.

## Related

- [`minss`](minss.md) -- the legacy SSE form.
- [`vminsd`](vminsd.md) -- returns the minimum scalar double precision value.
- [`vminps`](vminps.md) -- returns the minimum of every element.
- [`vmaxss`](vmaxss.md) -- returns the maximum.
