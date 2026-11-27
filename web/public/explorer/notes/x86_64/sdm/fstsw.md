# FSTSW/FNSTSW -- Store x87 FPU Status Word

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-392.

## Description

> Stores the current value of the x87 FPU status word in the destination location. The destination
> operand can be either a two-byte memory location or the AX register. The FSTSW instruction checks
> for and handles pending unmasked floating-point exceptions before storing the status word; the
> FNSTSW instruction does not.

## FPU flags affected

> The C0, C1, C2, and C3 are undefined.
