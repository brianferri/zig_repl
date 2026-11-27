# PACKUSDW -- Pack With Unsigned Saturation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-191.

## Description

> Converts packed signed doubleword integers in the first and second source operands into packed
> unsigned word integers using unsigned saturation to handle overflow conditions. If the signed
> doubleword value is beyond the range of an unsigned word (that is, greater than FFFFH or less
> than 0000H), the saturated unsigned word integer value of FFFFH or 0000H, respectively, is stored
> in the destination.
