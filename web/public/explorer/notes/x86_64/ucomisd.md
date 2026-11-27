# `ucomisd` -- **U**nordered **Com**pare **S**calar **D**ouble Precision Floating-Point Values and Set EFLAGS

[UCOMISD -- Unordered Compare Scalar Double Precision Floating-Point Values and Set
EFLAGS](sdm/ucomisd.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                     |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------------------------------------- |
| `66 0F 2E /r` | `UCOMISD xmm1, xmm2/m64` | SSE2  | Compare low double precision floating-point values in xmm1 and xmm2/mem64 and set the EFLAGS flags accordingly. |

The SDM doesn't spell out the `i` in `ucomisd`.

For `ucomisd xmm1, xmm2`, the low double precision values of each pair set ZF, PF and CF:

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

- [`vucomisd`](vucomisd.md) -- the VEX and EVEX forms.
- [`comisd`](comisd.md) -- the ordered compare, which signals invalid for a QNaN as well.
- [`ucomiss`](ucomiss.md) -- compares single precision values.
- [`cmpsd`](cmpsd.md) -- compares the low value into a mask.
