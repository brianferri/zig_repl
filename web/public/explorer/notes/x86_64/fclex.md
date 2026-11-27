# `fclex` -- **F**loating-Point **Cl**ear **Ex**ceptions

[FCLEX/FNCLEX -- Clear Exceptions](sdm/fclex.md)

## Opcodes

| Opcode     | Instruction | Description                                                                                         |
| ---------- | ----------- | --------------------------------------------------------------------------------------------------- |
| `9B DB E2` | `FCLEX`     | Clear floating-point exception flags after checking for pending unmasked floating-point exceptions. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Clear floating-point exception flags after checking for error conditions". Its encoding starts
with `9B`, the opcode of `fwait`; the entry says:

> The assembler issues two instructions for the FCLEX instruction (an FWAIT instruction followed
> by an FNCLEX instruction), and the processor executes each of these instructions separately.

## Related

- [`fnclex`](fnclex.md) -- the non-waiting form, which ignores pending unmasked exceptions.
- [`fwait`](fwait.md) -- the wait that this form runs first.
- [`fninit`](fninit.md) -- resets the whole FPU state.
