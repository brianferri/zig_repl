# WAIT/FWAIT -- Wait

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 6-1.

## Description

> Causes the processor to check for and handle pending, unmasked, floating-point exceptions before
> proceeding. (FWAIT is an alternate mnemonic for WAIT.)

## FPU flags affected

> The C0, C1, C2, and C3 flags are undefined.
