# `comisd` -- **Com**pare **S**calar Ordered **D**ouble Precision Floating-Point Values and Set EFLAGS

[COMISD -- Compare Scalar Ordered Double Precision Floating-Point Values and Set
EFLAGS](sdm/comisd.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                                     |
| ------------- | ----------------------- | ----- | --------------------------------------------------------------------------------------------------------------- |
| `66 0F 2F /r` | `COMISD xmm1, xmm2/m64` | SSE2  | Compare low double precision floating-point values in xmm1 and xmm2/mem64 and set the EFLAGS flags accordingly. |

The SDM doesn't spell out the `i` in `comisd`.

For `comisd xmm1, xmm2`, the low double precision values of each pair set ZF, PF and CF:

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

- [`vcomisd`](vcomisd.md) -- the VEX and EVEX forms.
- [`ucomisd`](ucomisd.md) -- the unordered compare, which signals invalid only for an SNaN.
- [`comiss`](comiss.md) -- compares single precision values.
- [`cmpsd`](cmpsd.md) -- compares the low value into a mask.
