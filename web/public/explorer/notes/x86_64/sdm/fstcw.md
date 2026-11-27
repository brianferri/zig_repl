# FSTCW/FNSTCW -- Store x87 FPU Control Word

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-388.

## Description

> Stores the current value of the FPU control word at the specified destination in memory. The
> FSTCW instruction checks for and handles pending unmasked floating-point exceptions before storing
> the control word; the FNSTCW instruction does not.

## FPU flags affected

> The C0, C1, C2, and C3 flags are undefined.
