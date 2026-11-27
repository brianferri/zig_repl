# PACKUSWB -- Pack With Unsigned Saturation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-196.

## Description

> Converts 4, 8, 16, or 32 signed word integers from the destination operand (first operand) and
> 4, 8, 16, or 32 signed word integers from the source operand (second operand) into 8, 16, 32 or
> 64 unsigned byte integers and stores the result in the destination operand. (See Figure 4-6 for
> an example of the packing operation.) If a signed word integer value is beyond the range of an
> unsigned byte integer (that is, greater than FFH or less than 00H), the saturated unsigned byte
> integer value of FFH or 00H, respectively, is stored in the destination.

## Flags affected

> None.
