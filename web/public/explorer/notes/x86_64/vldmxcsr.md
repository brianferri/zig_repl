# `vldmxcsr` -- **V**EX-Encoded **L**oa**d** **MXCSR** Register

[LDMXCSR -- Load MXCSR Register](sdm/ldmxcsr.md)

## Opcodes

| Opcode                | Instruction    | CPUID | Description                   |
| --------------------- | -------------- | ----- | ----------------------------- |
| `VEX.LZ.0F.WIG AE /2` | `VLDMXCSR m32` | AVX   | Load MXCSR register from m32. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`ldmxcsr`](ldmxcsr.md) -- the legacy SSE form.
- [`vstmxcsr`](vstmxcsr.md) -- stores the MXCSR register.
