# `finit` -- **F**loating-Point Unit, **Init**ialize

[FINIT/FNINIT -- Initialize Floating-Point Unit](sdm/finit.md)

## Opcodes

| Opcode     | Instruction | Description                                                                   |
| ---------- | ----------- | ----------------------------------------------------------------------------- |
| `9B DB E3` | `FINIT`     | Initialize FPU after checking for pending unmasked floating-point exceptions. |

Its encoding starts with `9B`, the opcode of `fwait`; the entry says:

> The assembler issues two instructions for the FINIT instruction (an FWAIT instruction followed
> by an FNINIT instruction), and the processor executes each of these instructions in separately.

## Related

- [`fninit`](fninit.md) -- the non-waiting form, which ignores pending unmasked exceptions.
- [`fwait`](fwait.md) -- the wait that this form runs first.
- [`fclex`](fclex.md) -- clears only the exception flags.
