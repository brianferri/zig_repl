# `vextracti128` -- **V**EX **Extract** **I**nteger **128** Bits

[VEXTRACTI128/VEXTRACTI32x4/VEXTRACTI64x2/VEXTRACTI32x8/VEXTRACTI64x4 -- Extract Packed
Integer Values](sdm/vextracti128.md)

## Opcodes

| Opcode                        | Instruction                          | CPUID | Description                                                                |
| ----------------------------- | ------------------------------------ | ----- | -------------------------------------------------------------------------- |
| `VEX.256.66.0F3A.W0 39 /r ib` | `VEXTRACTI128 xmm1/m128, ymm2, imm8` | AVX2  | Extract 128 bits of integer data from ymm2 and store results in xmm1/m128. |

The name follows the opcode-table description. The `V` stands for the VEX prefix: "If the VEX prefix
is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit 0 of the immediate picks the low or high half of the source. For
`vextracti128 xmm1, ymm2, 0`, drawn as quadwords with quadword 0 on the right:

```
quadword       3   2   1   0
ymm2          a3  a2  a1  a0
            ----------------
xmm1                  a1  a0
```

With a register destination, bits 128 and up of the full register are zeroed.

## Related

- [`vinserti128`](vinserti128.md) -- inserts 128 bits.
- [`vextractf128`](vextractf128.md) -- the floating-point version.
- [`vperm2i128`](vperm2i128.md) -- picks 128-bit halves from two sources.
