# STR -- Store Task Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-680.

## Description

> Stores the segment selector from the task register (TR) in the destination operand. The
> destination operand can be a general-purpose register or a memory location. The segment selector
> stored with this instruction points to the task state segment (TSS) for the currently running
> task.

## Flags affected

> None.
