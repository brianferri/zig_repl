# LZCNT -- Count the Number of Leading Zero Bits

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-578.

## Description

> LZCNT counts the number of leading most significant zero bits in a source operand (second
> operand) and returns the result in the destination (first operand). LZCNT is an extension of the
> BSR instruction. The key difference between the LZCNT and BSR instructions is that when the
> source operand is zero, LZCNT outputs the operand size to the destination operand, whereas BSR
> leaves the destination operand unmodified.

## Flags affected

> ZF flag is set to 1 in case of zero output (most significant bit of the source is set), and to 0
> otherwise, CF flag is set to 1 if input was zero and cleared otherwise. OF, SF, PF, and AF flags
> are undefined.
