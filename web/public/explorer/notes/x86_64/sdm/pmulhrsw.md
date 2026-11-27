# PMULHRSW -- Packed Multiply High With Round and Scale

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-375.

## Description

> PMULHRSW multiplies vertically each signed 16-bit integer from the destination operand (first
> operand) with the corresponding signed 16-bit integer of the source operand (second operand),
> producing intermediate, signed 32-bit integers. Each intermediate 32-bit integer is truncated to
> the 18 most significant bits. Rounding is always performed by adding 1 to the least significant
> bit of the 18-bit intermediate result. The final result is obtained by selecting the 16 bits
> immediately to the right of the most significant bit of each 18-bit intermediate result and
> packed to the destination operand.
