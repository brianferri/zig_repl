# `vmovhlps` -- **V**EX-Encoded **Mov**e **H**igh to **L**ow **P**acked **S**ingle Precision Floating-Point Values

[MOVHLPS -- Move Packed Single Precision Floating-Point Values High to Low](sdm/movhlps.md)

## Opcodes

| Opcode                 | Instruction                 | CPUID              | Description                                                                                                  |
| ---------------------- | --------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------ |
| `VEX.128.0F.WIG 12 /r` | `VMOVHLPS xmm1, xmm2, xmm3` | AVX                | Merge two packed single precision floating-point values from high quadword of xmm3 and low quadword of xmm2. |
| `EVEX.128.0F.W0 12 /r` | `VMOVHLPS xmm1, xmm2, xmm3` | AVX512F OR AVX10.1 | Merge two packed single precision floating-point values from high quadword of xmm3 and low quadword of xmm2. |

The entry title gives the name, with "High to Low" moved to the position the mnemonic puts it in,
and the `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and
the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmovhlps xmm1, xmm2, xmm3`, lane 0 on the right, both halves of the result come from high
halves:

```
lane           3   2   1   0
xmm2          a3  a2  a1  a0
xmm3          b3  b2  b1  b0
            ----------------
xmm1          a3  a2  b3  b2
```

The high half of `xmm3` goes low, the high half of `xmm2` stays high, and bits 128 and up of the
full register are zeroed.

## Related

- [`movhlps`](movhlps.md) -- the legacy SSE form.
- [`vmovlhps`](vmovlhps.md) -- moves low to high.
- [`vmovhps`](vmovhps.md) -- moves the high quadword to or from memory.
- [`vunpckhpd`](vunpckhpd.md) -- interleaves the high quadwords of two sources.
