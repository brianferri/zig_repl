# `fninit` -- **F**loating-Point Unit, **N**on-Waiting **Init**ialize

[FINIT/FNINIT -- Initialize Floating-Point Unit](sdm/finit.md)

## Opcodes

| Opcode  | Instruction | Description                                                                     |
| ------- | ----------- | ------------------------------------------------------------------------------- |
| `DB E3` | `FNINIT`    | Initialize FPU without checking for pending unmasked floating-point exceptions. |

> 1. See IA-32 Architecture Compatibility section below.

The `FNINIT` row carries that note in the SDM. The section it points to reads:

> When operating a Pentium or Intel486 processor in MS-DOS compatibility mode, it is possible
> (under unusual circumstances) for an FNINIT instruction to be interrupted prior to being executed
> to handle a pending FPU exception. See the section titled "No-Wait FPU Instructions Can Get FPU
> Interrupt in Window" in Appendix D of the Intel(R) 64 and IA-32 Architectures Software
> Developer's Manual, Volume 1, for a description of these circumstances. An FNINIT instruction
> cannot be interrupted in this way on later Intel processors, except for the Intel Quark(TM) X1000
> processor.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 8.3.12, calls
the "FN" forms the non-waiting versions.

## Related

- [`finit`](finit.md) -- checks for pending exceptions first.
- [`fnclex`](fnclex.md) -- clears only the exception flags, also as a non-waiting form.
