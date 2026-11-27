# `comiss` -- **Com**pare **S**calar Ordered **S**ingle Precision Floating-Point Values and Set EFLAGS

[COMISS -- Compare Scalar Ordered Single Precision Floating-Point Values and Set
EFLAGS](sdm/comiss.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                                     |
| ------------- | ----------------------- | ----- | --------------------------------------------------------------------------------------------------------------- |
| `NP 0F 2F /r` | `COMISS xmm1, xmm2/m32` | SSE   | Compare low single precision floating-point values in xmm1 and xmm2/mem32 and set the EFLAGS flags accordingly. |

The SDM doesn't spell out the `i` in `comiss`.

For `comiss xmm1, xmm2`, the low single precision values of each pair set ZF, PF and CF:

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

- [`vcomiss`](vcomiss.md) -- the VEX and EVEX forms.
- [`ucomiss`](ucomiss.md) -- the unordered compare, which signals invalid only on an SNaN.
- [`comisd`](comisd.md) -- compares the low double precision values.
- [`cmpss`](cmpss.md) -- compares into a mask in an XMM register.
