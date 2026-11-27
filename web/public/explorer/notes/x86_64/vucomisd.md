# `vucomisd` -- **V**EX-Encoded **U**nordered **Com**pare **S**calar **D**ouble Precision Floating-Point Values and Set EFLAGS

[UCOMISD -- Unordered Compare Scalar Double Precision Floating-Point Values and
Set EFLAGS](sdm/ucomisd.md)

## Opcodes

| Opcode                     | Instruction                    | CPUID              | Description                                                                                                     |
| -------------------------- | ------------------------------ | ------------------ | --------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.66.0F.WIG 2E /r`  | `VUCOMISD xmm1, xmm2/m64`      | AVX                | Compare low double precision floating-point values in xmm1 and xmm2/mem64 and set the EFLAGS flags accordingly. |
| `EVEX.LLIG.66.0F.W1 2E /r` | `VUCOMISD xmm1, xmm2/m64{sae}` | AVX512F OR AVX10.1 | Compare low double precision floating-point values in xmm1 and xmm2/m64 and set the EFLAGS flags accordingly.   |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives the rest, and the SDM doesn't spell out the `I`.

For `vucomisd xmm1, xmm2`, the low double precision values of each pair set ZF, PF and CF:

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

- [`ucomisd`](ucomisd.md) -- the legacy SSE2 form.
- [`vcomisd`](vcomisd.md) -- the ordered compare, which signals an invalid operation exception
  for a QNaN operand as well as an SNaN one.
- [`vucomiss`](vucomiss.md) -- the single precision form.
