# CMP -- Compare Two Operands

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-161.

## Description

> Compares the first source operand with the second source operand and sets the status flags in
> the EFLAGS register according to the results. The comparison is performed by subtracting the
> second operand from the first operand and then setting the status flags in the same manner as the
> SUB instruction. When an immediate value is used as an operand, it is sign-extended to the length
> of the first operand.

## Flags affected

> The CF, OF, SF, ZF, AF, and PF flags are set according to the result.
