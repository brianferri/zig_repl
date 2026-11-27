# CMPXCHG -- Compare and Exchange

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-194.

## Description

> Compares the value in the AL, AX, EAX, or RAX register with the first operand (destination
> operand). If the two values are equal, the second operand (source operand) is loaded into the
> destination operand. Otherwise, the destination operand is loaded into the AL, AX, EAX or RAX
> register. RAX register is available only in 64-bit mode.

## Flags affected

> The ZF flag is set if the values in the destination operand and register AL, AX, or EAX are
> equal; otherwise it is cleared. The CF, PF, AF, SF, and OF flags are set according to the results
> of the comparison operation.
