# PSLLW/PSLLD/PSLLQ -- Shift Packed Data Left Logical

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-443.

## Description

> Shifts the bits in the individual data elements (words, doublewords, or quadword) in the
> destination operand (first operand) to the left by the number of bits specified in the count
> operand (second operand). As the bits in the data elements are shifted left, the empty low-order
> bits are cleared (set to 0). If the value specified by the count operand is greater than 15 (for
> words), 31 (for doublewords), or 63 (for a quadword), then the destination operand is set to all
> 0s. Figure 4-17 gives an example of shifting words in a 64-bit operand.

## Flags affected

> None.
