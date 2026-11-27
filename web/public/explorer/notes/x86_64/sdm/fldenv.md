# FLDENV -- Load x87 FPU Environment

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-358.

## Description

> Loads the complete x87 FPU operating environment from memory into the FPU registers. The source
> operand specifies the first byte of the operating-environment data in memory. This data is
> typically written to the specified memory location by a FSTENV or FNSTENV instruction.

## FPU flags affected

> The C0, C1, C2, C3 flags are loaded.
