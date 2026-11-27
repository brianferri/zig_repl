# Jcc -- Jump if Condition Is Met

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-499.

## Description

> Checks the state of one or more of the status flags in the EFLAGS register (CF, OF, PF, SF, and
> ZF) and, if the flags are in the specified state (condition), performs a jump to the target
> instruction specified by the destination operand. A condition code (cc) is associated with each
> instruction to indicate the condition being tested for. If the condition is not satisfied, the
> jump is not performed and execution continues with the instruction following the Jcc
> instruction.

## Flags affected

> None.
