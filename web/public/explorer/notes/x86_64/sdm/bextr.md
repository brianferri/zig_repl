# BEXTR -- Bit Field Extract

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-77.

## Description

> Extracts contiguous bits from the first source operand (the second operand) using an index value
> and length value specified in the second source operand (the third operand). Bit 7:0 of the
> second source operand specifies the starting bit position of bit extraction. A START value
> exceeding the operand size will not extract any bits from the second source operand. Bit 15:8 of
> the second source operand specifies the maximum number of bits (LENGTH) beginning at the START
> position to extract. Only bit positions up to (OperandSize -1) of the first source operand are
> extracted. The extracted bits are written to the destination register, starting from the least
> significant bit. All higher order bits in the destination operand (starting at bit position
> LENGTH) are zeroed. The destination register is cleared if no bits are extracted.

## Flags affected

> ZF is updated based on the result. AF, SF, and PF are undefined. All other flags are cleared.
