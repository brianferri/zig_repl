# `vmovlps` -- **V**EX-Encoded **Mov**e **L**ow **P**acked **S**ingle Precision Floating-Point Values

[MOVLPS -- Move Low Packed Single Precision Floating-Point Values](sdm/movlps.md)

## Opcodes

| Opcode                 | Instruction               | CPUID              | Description                                                                                     |
| ---------------------- | ------------------------- | ------------------ | ----------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 12 /r` | `VMOVLPS xmm2, xmm1, m64` | AVX                | Merge two packed single precision floating-point values from m64 and the high quadword of xmm1. |
| `EVEX.128.0F.W0 12 /r` | `VMOVLPS xmm2, xmm1, m64` | AVX512F OR AVX10.1 | Merge two packed single precision floating-point values from m64 and the high quadword of xmm1. |
| `VEX.128.0F.WIG 13/r`  | `VMOVLPS m64, xmm1`       | AVX                | Move two packed single precision floating-point values from low quadword of xmm1 to m64.        |
| `EVEX.128.0F.W0 13/r`  | `VMOVLPS m64, xmm1`       | AVX512F OR AVX10.1 | Move two packed single precision floating-point values from low quadword of xmm1 to m64.        |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For the load `vmovlps xmm2, xmm1, m64`, lane 0 on the right, the low half comes from `m64` and
the high half from `xmm1`:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
m64                   m1  m0
            ----------------
xmm2          a3  a2  m1  m0
```

Bits 128 and up of the full register are zeroed. The store, `vmovlps m64, xmm1`, writes lanes 0
and 1 to `m64`.

## Related

- [`movlps`](movlps.md) -- the legacy SSE form.
- [`vmovhps`](vmovhps.md) -- moves the high quadword.
- [`vmovlpd`](vmovlpd.md) -- moves a double precision value.
- [`vmovlhps`](vmovlhps.md) -- moves the low quadword of a register to the high one.
