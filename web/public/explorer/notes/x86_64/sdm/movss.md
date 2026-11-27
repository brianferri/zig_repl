# MOVSS -- Move or Merge Scalar Single Precision Floating-Point Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-117.

## Description

> Moves a scalar single precision floating-point value from the source operand (second operand) to
> the destination operand (first operand). The source and destination operands can be XMM
> registers or 32-bit memory locations. This instruction can be used to move a single precision
> floating-point value to and from the low doubleword of an XMM register and a 32-bit memory
> location, or to move a single precision floating-point value between the low doublewords of two
> XMM registers. The instruction cannot be used to transfer data between memory locations.
