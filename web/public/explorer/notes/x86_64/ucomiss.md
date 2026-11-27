# `ucomiss` -- **U**nordered **Com**pare **S**calar **S**ingle Precision Floating-Point Values and Set EFLAGS

[UCOMISS -- Unordered Compare Scalar Single Precision Floating-Point Values and Set
EFLAGS](sdm/ucomiss.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                     |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------------------------------------- |
| `NP 0F 2E /r` | `UCOMISS xmm1, xmm2/m32` | SSE   | Compare low single precision floating-point values in xmm1 and xmm2/mem32 and set the EFLAGS flags accordingly. |

The SDM doesn't spell out the `i` in `ucomiss`.

For `ucomiss xmm1, xmm2`, the low single precision values of each pair set ZF, PF and CF:

```
              xmm1  xmm2    ZF    PF    CF
            ------------------------------
greater        2.5   1.5     0     0     0
less           1.5   2.5     0     0     1
equal          1.5   1.5     1     0     0
unordered      NaN   1.5     1     1     1
```

`ja` (CF = 0 and ZF = 0) jumps only for greater, `je` (ZF = 1) for equal and unordered, and `jp`
(PF = 1) only for unordered.

## Related

- [`vucomiss`](vucomiss.md) -- the VEX and EVEX forms.
- [`comiss`](comiss.md) -- the ordered compare, which signals invalid on a QNaN as well.
- [`ucomisd`](ucomisd.md) -- compares the low double precision values.
- [`cmpss`](cmpss.md) -- compares into a mask in an XMM register.
