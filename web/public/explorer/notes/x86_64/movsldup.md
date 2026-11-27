# `movsldup` -- **Mov**e Packed **S**ingle-FP **L**ow and **Dup**licate

[MOVSLDUP -- Replicate Single Precision Floating-Point Values](sdm/movsldup.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                                |
| ------------- | -------------------------- | ----- | ---------------------------------------------------------------------------------------------------------- |
| `F3 0F 12 /r` | `MOVSLDUP xmm1, xmm2/m128` | SSE3  | Move even index single precision floating-point values from xmm2/mem and duplicate each element into xmm1. |

The name is the one the SDM's Appendix B gives the VEX form (Table B-37, Volume 2D, page B-79):
"VMOVSLDUP -- Move Packed Single-FP Low and Duplicate". The low element of each pair, the
even-indexed one, is copied over both places of that pair.

For `movsldup xmm1, xmm2`, dword 0 on the right:

```
dword            3     2     1     0
xmm2            a3    a2    a1    a0
            ------------------------
xmm1            a2    a2    a0    a0
```

## Related

- [`vmovsldup`](vmovsldup.md) -- the VEX form.
- [`movshdup`](movshdup.md) -- duplicates the high element of each pair.
- [`movddup`](movddup.md) -- duplicates the low double.
