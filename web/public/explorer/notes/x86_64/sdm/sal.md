# SAL/SAR/SHL/SHR -- Shift

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-603.

## Description

> Shifts the bits in the first operand (destination operand) to the left or right by the number of
> bits specified in the second operand (count operand). Bits shifted beyond the destination operand
> boundary are first shifted into the CF flag, then discarded. At the end of the shift operation,
> the CF flag contains the last bit shifted out of the destination operand.

## Flags affected

> The CF flag contains the value of the last bit shifted out of the destination operand; it is
> undefined for SHL and SHR instructions where the count is greater than or equal to the size (in
> bits) of the destination operand. The OF flag is affected only for 1-bit shifts (see "Description"
> above); otherwise, it is undefined. The SF, ZF, and PF flags are set according to the result. If
> the count is 0, the flags are not affected. For a non-zero count, the AF flag is undefined.
