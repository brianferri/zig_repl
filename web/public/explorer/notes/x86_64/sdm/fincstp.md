# FINCSTP -- Increment Stack-Top Pointer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-344.

## Description

> Adds one to the TOP field of the FPU status word (increments the top-of-stack pointer). If the TOP
> field contains a 7, it is set to 0. The effect of this instruction is to rotate the stack by one
> position. The contents of the FPU data registers and tag register are not affected. This
> operation is not equivalent to popping the stack, because the tag for the previous top-of-stack
> register is not marked empty.

## FPU flags affected

> The C1 flag is set to 0. The C0, C2, and C3 flags are undefined.
