# VPMASKMOV -- Conditional SIMD Integer Packed Loads and Stores

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-571.

## Description

> Conditionally moves packed data elements from the second source operand into the corresponding
> data element of the destination operand, depending on the mask bits associated with each data
> element. The mask bits are specified in the first source operand.
