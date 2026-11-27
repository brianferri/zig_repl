# TZCNT -- Count the Number of Trailing Zero Bits

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-731.

## Description

> TZCNT counts the number of trailing least significant zero bits in source operand (second
> operand) and returns the result in the destination operand (first operand). TZCNT is an extension
> of the BSF instruction. The key difference between the TZCNT and BSF instructions is that when
> the source operand is zero, TZCNT outputs the operand size to the destination operand, whereas
> BSF leaves the destination operand unmodified.

## Flags affected

> ZF is set to 1 in case of zero output (least significant bit of the source is set), and to 0
> otherwise, CF is set to 1 if the input was zero and cleared otherwise. OF, SF, PF, and AF flags
> are undefined.
