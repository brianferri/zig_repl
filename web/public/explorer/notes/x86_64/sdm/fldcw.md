# FLDCW -- Load x87 FPU Control Word

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-356.

## Description

> Loads the 16-bit source operand into the FPU control word. The source operand is a memory
> location. This instruction is typically used to establish or change the FPU's mode of operation.

## FPU flags affected

> C0, C1, C2, C3 undefined.
