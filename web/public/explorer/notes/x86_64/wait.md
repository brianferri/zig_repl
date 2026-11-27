# `wait` -- **Wait**

[WAIT/FWAIT -- Wait](sdm/wait.md)

## Opcodes

| Opcode | Instruction | Description                                       |
| ------ | ----------- | ------------------------------------------------- |
| `9B`   | `WAIT`      | Check pending unmasked floating-point exceptions. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists
WAIT/FWAIT as "Wait for FPU".

## Related

- [`fwait`](fwait.md) -- the alternate mnemonic for the same opcode.
- [`fnstsw`](fnstsw.md), [`fnstcw`](fnstcw.md), [`fnsave`](fnsave.md), [`fnstenv`](fnstenv.md),
  [`fnclex`](fnclex.md), [`fninit`](fninit.md) -- the non-waiting forms, which this opcode turns
  into the waiting ones when it precedes them.
