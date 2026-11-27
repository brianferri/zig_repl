# `vmovd` -- **V**EX-Encoded **Mov**e **D**oubleword

[MOVD/MOVQ -- Move Doubleword/Move Quadword](sdm/movd.md)

## Opcodes

| Opcode                    | Instruction           | CPUID              | Description                                  |
| ------------------------- | --------------------- | ------------------ | -------------------------------------------- |
| `VEX.128.66.0F.W0 6E /`   | `VMOVD xmm1, r32/m32` | AVX                | Move doubleword from r/m32 to xmm1.          |
| `VEX.128.66.0F.W0 7E /r`  | `VMOVD r32/m32, xmm1` | AVX                | Move doubleword from xmm1 register to r/m32. |
| `EVEX.128.66.0F.W0 6E /r` | `VMOVD xmm1, r32/m32` | AVX512F OR AVX10.1 | Move doubleword from r/m32 to xmm1.          |
| `EVEX.128.66.0F.W0 7E /r` | `VMOVD r32/m32, xmm1` | AVX512F OR AVX10.1 | Move doubleword from xmm1 register to r/m32. |

The SDM prints the first opcode as `6E /`; the other rows end in `/r`.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmovd xmm1, r32`, drawn across `ymm1`, whose low half is `xmm1`, doubleword 0 on the right:

```
dword          7   6   5   4   3   2   1   0
ymm1          c7  c6  c5  c4  c3  c2  c1  c0
r32                                       r0
            --------------------------------
ymm1           0   0   0   0   0   0   0  r0
```

The doubleword lands in bits 31:0, and every bit above it is zeroed. The store form,
`vmovd r32/m32, xmm1`, copies doubleword 0 out.

## Related

- [`movd`](movd.md) -- the legacy MMX and SSE2 form.
- [`vmovq`](vmovq.md) -- moves a quadword.
- [`vpextrd`](vpextrd.md) -- extracts any doubleword of an XMM register.
- [`vpinsrd`](vpinsrd.md) -- inserts a doubleword at any position.
