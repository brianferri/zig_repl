# PSIGNB/PSIGNW/PSIGND -- Packed SIGN

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-437.

## Description

> (V)PSIGNB/(V)PSIGNW/(V)PSIGND negates each data element of the destination operand (the first
> operand) if the signed integer value of the corresponding data element in the source operand
> (the second operand) is less than zero. If the signed integer value of a data element in the
> source operand is positive, the corresponding data element in the destination operand is
> unchanged. If a data element in the source operand is zero, the corresponding data element in
> the destination operand is set to zero.
