# `vmovhpd` -- **V**EX-Encoded **Mov**e **H**igh **P**acked **D**ouble Precision Floating-Point Value

[MOVHPD -- Move High Packed Double Precision Floating-Point Value](sdm/movhpd.md)

## Opcodes

| Opcode                    | Instruction               | CPUID              | Description                                                                        |
| ------------------------- | ------------------------- | ------------------ | ---------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 16 /r` | `VMOVHPD xmm2, xmm1, m64` | AVX                | Merge double precision floating-point value from m64 and the low quadword of xmm1. |
| `EVEX.128.66.0F.W1 16 /r` | `VMOVHPD xmm2, xmm1, m64` | AVX512F OR AVX10.1 | Merge double precision floating-point value from m64 and the low quadword of xmm1. |
| `VEX.128.66.0F.WIG 17 /r` | `VMOVHPD m64, xmm1`       | AVX                | Move double precision floating-point value from high quadword of xmm1 to m64.      |
| `EVEX.128.66.0F.W1 17 /r` | `VMOVHPD m64, xmm1`       | AVX512F OR AVX10.1 | Move double precision floating-point value from high quadword of xmm1 to m64.      |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For the load `vmovhpd xmm2, xmm1, m64`, lane 0 on the right, lane 0 comes from `xmm1` and lane 1
from `m64`:

```
lane           1   0
xmm1          a1  a0
m64               m0
            --------
xmm2          m0  a0
```

Bits 128 and up of the full register are zeroed. The store, `vmovhpd m64, xmm1`, writes lane 1
to `m64`.

## Related

- [`movhpd`](movhpd.md) -- the legacy SSE2 form.
- [`vmovlpd`](vmovlpd.md) -- moves the low quadword.
- [`vmovhps`](vmovhps.md) -- moves two single precision values.
