# `vmovlhps` -- **V**EX-Encoded **Mov**e **L**ow to **H**igh **P**acked **S**ingle Precision Floating-Point Values

[MOVLHPS -- Move Packed Single Precision Floating-Point Values Low to High](sdm/movlhps.md)

## Opcodes

| Opcode                 | Instruction                 | CPUID              | Description                                                                                                 |
| ---------------------- | --------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 16 /r` | `VMOVLHPS xmm1, xmm2, xmm3` | AVX                | Merge two packed single precision floating-point values from low quadword of xmm3 and low quadword of xmm2. |
| `EVEX.128.0F.W0 16 /r` | `VMOVLHPS xmm1, xmm2, xmm3` | AVX512F OR AVX10.1 | Merge two packed single precision floating-point values from low quadword of xmm3 and low quadword of xmm2. |

The entry title gives the name, with "Low to High" moved to the position the mnemonic puts it in,
and the `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and
the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmovlhps xmm1, xmm2, xmm3`, lane 0 on the right, both halves of the result come from low
halves:

```
lane           3   2   1   0
xmm2          a3  a2  a1  a0
xmm3          b3  b2  b1  b0
            ----------------
xmm1          b1  b0  a1  a0
```

The low half of `xmm2` stays low, the low half of `xmm3` goes high, and bits 128 and up of the
full register are zeroed.

## Related

- [`movlhps`](movlhps.md) -- the legacy SSE form.
- [`vmovhlps`](vmovhlps.md) -- moves high to low.
- [`vmovlps`](vmovlps.md) -- moves the low quadword to or from memory.
- [`vunpcklpd`](vunpcklpd.md) -- interleaves the low quadwords of two sources.
