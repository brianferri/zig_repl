# `extractps` -- **Extract** From **P**acked **S**ingle Precision Floats

[EXTRACTPS -- Extract Packed Floating-Point Values](sdm/extractps.md)

## Opcodes

| Opcode              | Instruction                     | CPUID  | Description                                                                                                                                                                               |
| ------------------- | ------------------------------- | ------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 17 /r ib` | `EXTRACTPS reg/m32, xmm1, imm8` | SSE4_1 | Extract one single precision floating-point value from xmm1 at the offset specified by imm8 and store the result in reg or m32. Zero extend the results in 64-bit register if applicable. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-64).

The value moves as raw bits, so a general-purpose destination receives the float's bit pattern.
The low two bits of the immediate pick the element. For `extractps reg, xmm1, 2` with a 32-bit
`reg`, element 0 on the right:

```
element        3   2   1   0
xmm1          a3  a2  a1  a0
            ----------------
r32                       a2
```

With a 64-bit `reg`, bits 63:32 are zeroed.

## Related

- [`vextractps`](vextractps.md) -- the VEX form.
- [`insertps`](insertps.md) -- inserts a single precision value.
- [`pextrd`](pextrd.md) -- extracts a doubleword.
