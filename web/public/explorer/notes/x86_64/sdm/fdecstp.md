# FDECSTP -- Decrement Stack-Top Pointer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-332.

## Description

> Subtracts one from the TOP field of the FPU status word (decrements the top-of-stack pointer). If
> the TOP field contains a 0, it is set to 7. The effect of this instruction is to rotate the stack
> by one position. The contents of the FPU data registers and tag register are not affected.

## FPU flags affected

> The C1 flag is set to 0. The C0, C2, and C3 flags are undefined.
