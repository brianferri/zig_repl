# PSRAW/PSRAD/PSRAQ -- Shift Packed Data Right Arithmetic

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-455.

## Description

> Shifts the bits in the individual data elements (words, doublewords or quadwords) in the
> destination operand (first operand) to the right by the number of bits specified in the count
> operand (second operand). As the bits in the data elements are shifted right, the empty
> high-order bits are filled with the initial value of the sign bit of the data element. If the
> value specified by the count operand is greater than 15 (for words), 31 (for doublewords), or 63
> (for quadwords), each destination data element is filled with the initial value of the sign bit
> of the element. (Figure 4-18 gives an example of shifting words in a 64-bit operand.)

## Flags affected

> None.
