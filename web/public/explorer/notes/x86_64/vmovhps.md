# `vmovhps` -- **V**EX-Encoded **Mov**e **H**igh **P**acked **S**ingle Precision Floating-Point Values

[MOVHPS -- Move High Packed Single Precision Floating-Point Values](sdm/movhps.md)

## Opcodes

| Opcode                 | Instruction               | CPUID              | Description                                                                                    |
| ---------------------- | ------------------------- | ------------------ | ---------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 16 /r` | `VMOVHPS xmm2, xmm1, m64` | AVX                | Merge two packed single precision floating-point values from m64 and the low quadword of xmm1. |
| `EVEX.128.0F.W0 16 /r` | `VMOVHPS xmm2, xmm1, m64` | AVX512F OR AVX10.1 | Merge two packed single precision floating-point values from m64 and the low quadword of xmm1. |
| `VEX.128.0F.WIG 17 /r` | `VMOVHPS m64, xmm1`       | AVX                | Move two packed single precision floating-point values from high quadword of xmm1 to m64.      |
| `EVEX.128.0F.W0 17 /r` | `VMOVHPS m64, xmm1`       | AVX512F OR AVX10.1 | Move two packed single precision floating-point values from high quadword of xmm1 to m64.      |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For the load `vmovhps xmm2, xmm1, m64`, lane 0 on the right, the low half comes from `xmm1` and
the high half from `m64`:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
m64                   m1  m0
            ----------------
xmm2          m1  m0  a1  a0
```

Bits 128 and up of the full register are zeroed. The store, `vmovhps m64, xmm1`, writes lanes 2
and 3 to `m64`.

## Related

- [`movhps`](movhps.md) -- the legacy SSE form.
- [`vmovlps`](vmovlps.md) -- moves the low quadword.
- [`vmovhpd`](vmovhpd.md) -- moves a double precision value.
- [`vmovhlps`](vmovhlps.md) -- moves the high quadword of a register to the low one.
