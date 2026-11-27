# BSF -- Bit Scan Forward

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-107.

## Description

> Searches the source operand (second operand) for the least significant set bit (1 bit). If a
> least significant 1 bit is found, its bit index is stored in the destination operand (first
> operand). The source operand can be a register or a memory location; the destination operand is
> a register. The bit index is an unsigned offset from bit 0 of the source operand. If the content
> of the source operand is zero, the destination operand is unmodified.

## Flags affected

> The ZF flag is set to 1 if the source operand is 0; otherwise, the ZF flag is cleared. The PF
> flag is set to 1 if the number of bits set in the source operand is even; otherwise, it is
> cleared. The CF, OF, SF, and AF flags are all cleared.
