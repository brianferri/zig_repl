# `fucom` -- **F**loating-Point **U**nordered **Com**pare

[FUCOM/FUCOMP/FUCOMPP -- Unordered Compare Floating-Point Values](sdm/fucom.md)

## Opcodes

| Opcode    | Instruction   | Description               |
| --------- | ------------- | ------------------------- |
| `DD E0+i` | `FUCOM ST(i)` | Compare ST(0) with ST(i). |
| `DD E1`   | `FUCOM`       | Compare ST(0) with ST(1). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Unordered compare floating-point".

The entry's table of results:

| Comparison Results* | C3  | C2  | C0  |
| ------------------- | --- | --- | --- |
| ST0 > ST(i)         | 0   | 0   | 0   |
| ST0 < ST(i)         | 0   | 0   | 1   |
| ST0 = ST(i)         | 1   | 0   | 0   |
| Unordered           | 1   | 1   | 1   |

> * Flags not set if unmasked invalid-arithmetic-operand (#IA) exception is generated.

Where FCOM raises #IA for a NaN of any kind, FUCOM raises it only for an SNaN or an unsupported
format; a QNaN sets the flags to unordered.

For `fucom st(1)` with a quiet NaN in ST(0) and 2.0 in ST(1), the high byte of the status word
afterwards:

```
bit                 15  14  13  12  11  10   9   8
status word          B  C3  [  TOP   ]  C2  C1  C0
after fucom          0   1   1   1   0   1   0   1
```

C3, C2, C0 = 111 is unordered. The NaN is quiet, so FUCOM doesn't raise #IA for it.

## Related

- [`fucomp`](fucomp.md) -- compares and pops.
- [`fucompp`](fucompp.md) -- compares and pops twice.
- [`fcom`](fcom.md) -- raises #IA for QNaNs too.
- [`fucomi`](fucomi.md) -- sets EFLAGS directly.
- [`fnstsw`](fnstsw.md) -- copies the condition codes out to AX.
