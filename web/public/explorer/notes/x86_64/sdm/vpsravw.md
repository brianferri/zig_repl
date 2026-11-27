# VPSRAVW/VPSRAVD/VPSRAVQ -- Variable Bit Shift Right Arithmetic

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-641.

## Description

> Shifts the bits in the individual data elements (word/doublewords/quadword) in the first source
> operand (the second operand) to the right by the number of bits specified in the count value of
> respective data elements in the second source operand (the third operand). As the bits in the
> data elements are shifted right, the empty high-order bits are set to the MSB (sign extension).
