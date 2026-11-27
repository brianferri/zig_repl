# CMOVcc -- Conditional Move

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-157.

## Description

> Each of the CMOVcc instructions performs a move operation if the status flags in the EFLAGS
> register (CF, OF, PF, SF, and ZF) are in a specified state (or condition). A condition code (cc)
> is associated with each instruction to indicate the condition being tested for. If the condition
> is not satisfied, a move is not performed and execution continues with the instruction following
> the CMOVcc instruction.

## Flags affected

> None.
