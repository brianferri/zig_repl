# FSAVE/FNSAVE -- Store x87 FPU State

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-375.

## Description

> Stores the current FPU state (operating environment and register stack) at the specified
> destination in memory, and then re-initializes the FPU. The FSAVE instruction checks for and
> handles pending unmasked floating-point exceptions before storing the FPU state; the FNSAVE
> instruction does not.

## FPU flags affected

> The C0, C1, C2, and C3 flags are saved and then cleared.
