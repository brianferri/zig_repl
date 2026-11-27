# FINIT/FNINIT -- Initialize Floating-Point Unit

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-345.

## Description

> Sets the FPU control, status, tag, instruction pointer, and data pointer registers to their
> default states. The FPU control word is set to 037FH (round to nearest, all exceptions masked,
> 64-bit precision). The status word is cleared (no exception flags set, TOP is set to 0). The data
> registers in the register stack are left unchanged, but they are all tagged as empty (11B). Both
> the instruction and data pointers are cleared.

## FPU flags affected

> C0, C1, C2, C3 set to 0.
