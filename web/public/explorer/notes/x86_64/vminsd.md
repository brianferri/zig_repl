# `vminsd` -- **V**EX-Encoded Return **Min**imum **S**calar **D**ouble Precision Floating-Point Value

[MINSD -- Return Minimum Scalar Double Precision Floating-Point Value](sdm/minsd.md)

## Opcodes

| Opcode                     | Instruction                                | CPUID              | Description                                                                                |
| -------------------------- | ------------------------------------------ | ------------------ | ------------------------------------------------------------------------------------------ |
| `VEX.LIG.F2.0F.WIG 5D /r`  | `VMINSD xmm1, xmm2, xmm3/m64`              | AVX                | Return the minimum scalar double precision floating-point value between xmm3/m64 and xmm2. |
| `EVEX.LLIG.F2.0F.W1 5D /r` | `VMINSD xmm1 {k1}{z}, xmm2, xmm3/m64{sae}` | AVX512F OR AVX10.1 | Return the minimum scalar double precision floating-point value between xmm3/m64 and xmm2. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vminsd xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             1     0
xmm2            -3     0
xmm3             3    -0
            ------------
xmm1            -3    -0
```

Lane 0 compares two zeros and is the `xmm3` one, -0. Lane 1 is copied from `xmm2`, and the
destination register's bits above 127 are zeroed.

## Related

- [`minsd`](minsd.md) -- the legacy SSE2 form.
- [`vminss`](vminss.md) -- returns the minimum scalar single precision value.
- [`vminpd`](vminpd.md) -- returns the minimum of every element.
- [`vmaxsd`](vmaxsd.md) -- returns the maximum.
