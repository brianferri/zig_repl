# RCL/RCR/ROL/ROR -- Rotate

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-533.

## Description

> Shifts (rotates) the bits of the first operand (destination operand) the number of bit positions
> specified in the second operand (count operand) and stores the result in the destination
> operand. The destination operand can be a register or a memory location; the count operand is an
> unsigned integer that can be an immediate or a value in the CL register. The count is masked to
> 5 bits (or 6 bits if in 64-bit mode and REX.W = 1).

## Flags affected

> For RCL and RCR instructions, a zero-bit rotate does nothing, i.e., affects no flags. For ROL
> and ROR instructions, if the masked count is 0, the flags are not affected. If the masked count
> is 1, then the OF flag is affected, otherwise (masked count is greater than 1) the OF flag is
> undefined.

> For all instructions, the CF flag is affected when the masked count is non-zero. The SF, ZF,
> AF, and PF flags are always unaffected.
