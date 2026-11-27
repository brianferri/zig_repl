# FRSTOR -- Restore x87 FPU State

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-373.

## Description

> Loads the FPU state (operating environment and register stack) from the memory area specified
> with the source operand. This state data is typically written to the specified memory location by
> a previous FSAVE/FNSAVE instruction.

## FPU flags affected

> The C0, C1, C2, C3 flags are loaded.
