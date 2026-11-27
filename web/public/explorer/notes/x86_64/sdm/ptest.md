# PTEST -- Logical Compare

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-498.

## Description

> PTEST and VPTEST set the ZF flag if all bits in the result are 0 of the bitwise AND of the first
> source operand (first operand) and the second source operand (second operand). VPTEST sets the CF
> flag if all bits in the result are 0 of the bitwise AND of the second source operand (second
> operand) and the logical NOT of the destination operand.

## Flags affected

> The OF, AF, PF, SF flags are cleared and the ZF, CF flags are set according to the operation.
