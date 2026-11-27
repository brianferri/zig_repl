# `vstmxcsr` -- **V**EX-Encoded **St**ore **MXCSR** Register State

[STMXCSR -- Store MXCSR Register State](sdm/stmxcsr.md)

| Opcode                | Instruction    | CPUID | Description                              |
| --------------------- | -------------- | ----- | ---------------------------------------- |
| `VEX.LZ.0F.WIG AE /3` | `VSTMXCSR m32` | AVX   | Store contents of MXCSR register to m32. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`stmxcsr`](stmxcsr.md) -- the legacy SSE form.
- [`vldmxcsr`](vldmxcsr.md) -- loads the MXCSR register.
