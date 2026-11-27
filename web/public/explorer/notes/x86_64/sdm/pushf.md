# PUSHF/PUSHFD/PUSHFQ -- Push EFLAGS Register Onto the Stack

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-528.

## Description

> Decrements the stack pointer by 4 (if the current operand-size attribute is 32) and pushes the
> entire contents of the EFLAGS register onto the stack, or decrements the stack pointer by 2 (if
> the operand-size attribute is 16) and pushes the lower 16 bits of the EFLAGS register (that is,
> the FLAGS register) onto the stack. These instructions reverse the operation of the POPF/POPFD
> instructions.

## Flags affected

> None.
