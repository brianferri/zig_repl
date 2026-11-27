# INCSSPD/INCSSPQ -- Increment Shadow Stack Pointer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-459.

## Description

> This instruction can be used to increment the current shadow stack pointer by the operand size of
> the instruction times the unsigned 8-bit value specified by bits 7:0 in the source operand. The
> instruction performs a pop and discard of the first and last element on the shadow stack in the
> range specified by the unsigned 8-bit value in bits 7:0 of the source operand.

## Flags affected

> None.
