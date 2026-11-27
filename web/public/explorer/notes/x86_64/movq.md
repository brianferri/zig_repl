# `movq` -- **Mov**e **Q**uadword

[MOVD/MOVQ -- Move Doubleword/Move Quadword](sdm/movd.md)

[MOVQ -- Move Quadword](sdm/movq.md)

## Opcodes

| Opcode                | Instruction           | CPUID | Description                               |
| --------------------- | --------------------- | ----- | ----------------------------------------- |
| `NP REX.W + 0F 6E /r` | `MOVQ mm, r/m64`      | MMX   | Move quadword from r/m64 to mm.           |
| `NP REX.W + 0F 7E /r` | `MOVQ r/m64, mm`      | MMX   | Move quadword from mm to r/m64.           |
| `66 REX.W 0F 6E /r`   | `MOVQ xmm, r/m64`     | SSE2  | Move quadword from r/m64 to xmm.          |
| `66 REX.W 0F 7E /r`   | `MOVQ r/m64, xmm`     | SSE2  | Move quadword from xmm register to r/m64. |
| `NP 0F 6F /r`         | `MOVQ mm, mm/m64`     | MMX   | Move quadword from mm/m64 to mm.          |
| `NP 0F 7F /r`         | `MOVQ mm/m64, mm`     | MMX   | Move quadword from mm to mm/m64.          |
| `F3 0F 7E /r`         | `MOVQ xmm1, xmm2/m64` | SSE2  | Move quadword from xmm2/mem64 to xmm1.    |
| `66 0F D6 /r`         | `MOVQ xmm2/m64, xmm1` | SSE2  | Move quadword from xmm1 to xmm2/mem64.    |

The first four rows come from the MOVD/MOVQ entry and move a quadword between a general-purpose
register or memory and an MMX or XMM register; the rest come from the MOVQ entry.

For `movq xmm0, xmm1` with every bit of xmm0 set before, quadwords in hex, quadword 0 on the right:

```
quadword                        1                  0
xmm0 before     FFFFFFFFFFFFFFFFH  FFFFFFFFFFFFFFFFH
xmm1            3333333344444444H  1111111122222222H
          ------------------------------------------
xmm0 after      0000000000000000H  1111111122222222H
```

The low quadword of xmm1 moves, and the high quadword of xmm0 is cleared.

## Related

- [`movd`](movd.md) -- moves a doubleword with the first four opcodes, REX.W cleared.
- [`vmovq`](vmovq.md) -- the VEX and EVEX forms.
- [`movq2dq`](movq2dq.md), [`movdq2q`](movdq2q.md) -- move a quadword between an MMX and an XMM
  register.
