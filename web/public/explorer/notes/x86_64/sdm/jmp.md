# JMP -- Jump

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-504.

## Description

> Transfers program control to a different point in the instruction stream without recording
> return information. The destination (target) operand specifies the address of the instruction
> being jumped to. This operand can be an immediate value, a general-purpose register, or a memory
> location.

## Flags affected

> All flags are affected if a task switch occurs; no flags are affected if a task switch does not
> occur.
