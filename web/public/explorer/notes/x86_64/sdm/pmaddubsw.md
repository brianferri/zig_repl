# PMADDUBSW -- Multiply and Add Packed Signed and Unsigned Bytes

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-310.

## Description

> (V)PMADDUBSW multiplies vertically each unsigned byte of the destination operand (first operand)
> with the corresponding signed byte of the source operand (second operand), producing
> intermediate signed 16-bit integers. Each adjacent pair of signed words is added and the
> saturated result is packed to the destination operand. For example, the lowest-order bytes (bits
> 7-0) in the source and destination operands are multiplied and the intermediate signed word
> result is added with the corresponding intermediate result from the 2nd lowest-order bytes (bits
> 15-8) of the operands; the sign-saturated result is stored in the lowest word of the destination
> register (15-0). The same operation is performed on the other pairs of adjacent bytes. Both
> operands can be MMX register or XMM registers. When the source operand is a 128-bit memory
> operand, the operand must be aligned on a 16-byte boundary or a general-protection exception
> (#GP) will be generated.
