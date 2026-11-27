# `movshdup` -- **Mov**e Packed **S**ingle-FP **H**igh and **Dup**licate

[MOVSHDUP -- Replicate Single Precision Floating-Point Values](sdm/movshdup.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                               |
| ------------- | -------------------------- | ----- | --------------------------------------------------------------------------------------------------------- |
| `F3 0F 16 /r` | `MOVSHDUP xmm1, xmm2/m128` | SSE3  | Move odd index single precision floating-point values from xmm2/mem and duplicate each element into xmm1. |

The name is the one the SDM's Appendix B gives the VEX form (Table B-37, Volume 2D, page B-79):
"VMOVSHDUP -- Move Packed Single-FP High and Duplicate". The high element of each pair, the
odd-indexed one, is copied over both places of that pair.

For `movshdup xmm1, xmm2`, dword 0 on the right:

```
dword            3     2     1     0
xmm2            a3    a2    a1    a0
            ------------------------
xmm1            a3    a3    a1    a1
```

## Related

- [`vmovshdup`](vmovshdup.md) -- the VEX form.
- [`movsldup`](movsldup.md) -- duplicates the low element of each pair.
- [`movddup`](movddup.md) -- duplicates the low double.
