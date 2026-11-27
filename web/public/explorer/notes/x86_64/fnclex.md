# `fnclex` -- **F**loating-Point **N**on-Waiting **Cl**ear **Ex**ceptions

[FCLEX/FNCLEX -- Clear Exceptions](sdm/fclex.md)

## Opcodes

| Opcode  | Instruction | Description                                                                                           |
| ------- | ----------- | ----------------------------------------------------------------------------------------------------- |
| `DB E2` | `FNCLEX`    | Clear floating-point exception flags without checking for pending unmasked floating-point exceptions. |

> 1. See IA-32 Architecture Compatibility section below.

The `FNCLEX` row carries that note in the SDM. The section it points to reads:

> When operating a Pentium or Intel486 processor in MS-DOS* compatibility mode, it is possible
> (under unusual circumstances) for an FNCLEX instruction to be interrupted prior to being executed
> to handle a pending FPU exception. See the section titled "No-Wait FPU Instructions Can Get FPU
> Interrupt in Window" in Appendix D of the Intel(R) 64 and IA-32 Architectures Software
> Developer's Manual, Volume 1, for a description of these circumstances. An FNCLEX instruction
> cannot be interrupted in this way on later Intel processors, except for the Intel Quark(TM) X1000
> processor.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Clear floating-point exception flags without checking for error conditions", and Section 8.3.12
calls the "FN" forms the non-waiting versions.

## Related

- [`fclex`](fclex.md) -- checks for pending exceptions first.
- [`fninit`](fninit.md) -- resets the whole FPU state, also as a non-waiting form.
