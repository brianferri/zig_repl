# FNOP -- No Operation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-363.

## Description

> Performs no FPU operation. This instruction takes up space in the instruction stream but does not
> affect the FPU or machine context, except the EIP register and the FPU Instruction Pointer.

## FPU flags affected

> C0, C1, C2, C3 undefined.
