# SHRD -- Double Precision Shift Right

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-643.

## Description

> The SHRD instruction is useful for multi-precision shifts of 64 bits or more.

## Flags affected

> If the count is 1 or greater, the CF flag is filled with the last bit shifted out of the
> destination operand and the SF, ZF, and PF flags are set according to the value of the result.
> For a 1-bit shift, the OF flag is set if a sign change occurred; otherwise, it is cleared. For
> shifts greater than 1 bit, the OF flag is undefined. If a shift occurs, the AF flag is undefined.
> If the count operand is 0, the flags are not affected. If the count is greater than the operand
> size, the flags are undefined.
