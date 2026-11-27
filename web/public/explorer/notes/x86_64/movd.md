# `movd` -- **Mov**e **D**oubleword

[MOVD/MOVQ -- Move Doubleword/Move Quadword](sdm/movd.md)

## Opcodes

| Opcode        | Instruction       | CPUID | Description                                 |
| ------------- | ----------------- | ----- | ------------------------------------------- |
| `NP 0F 6E /r` | `MOVD mm, r/m32`  | MMX   | Move doubleword from r/m32 to mm.           |
| `NP 0F 7E /r` | `MOVD r/m32, mm`  | MMX   | Move doubleword from mm to r/m32.           |
| `66 0F 6E /r` | `MOVD xmm, r/m32` | SSE2  | Move doubleword from r/m32 to xmm.          |
| `66 0F 7E /r` | `MOVD r/m32, xmm` | SSE2  | Move doubleword from xmm register to r/m32. |

For `movd mm0, eax` with EAX = 12345678H and every bit of mm0 set before, bytes in hex, byte 0 on
the right:

```
byte             7   6   5   4   3   2   1   0
mm0 before      FF  FF  FF  FF  FF  FF  FF  FF
eax                             12  34  56  78
          ------------------------------------
mm0 after       00  00  00  00  12  34  56  78
```

The doubleword fills bytes 0 to 3 and the upper four bytes are cleared.

## Related

- [`movq`](movq.md) -- moves a quadword with these opcodes plus REX.W.
- [`vmovd`](vmovd.md) -- the VEX and EVEX forms.
