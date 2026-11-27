# BZHI -- Zero High Bits Starting with Specified Bit Position

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-120.

## Description

> BZHI copies the bits of the first source operand (the second operand) into the destination
> operand (the first operand) and clears the higher bits in the destination according to the INDEX
> value specified by the second source operand (the third operand). The INDEX is specified by bits
> 7:0 of the second source operand. The INDEX value is saturated at the value of OperandSize -1.
> CF is set, if the number contained in the 8 low bits of the third operand is greater than
> OperandSize -1.

## Flags affected

> ZF and SF flags are updated based on the result. CF flag is set as specified in the Operation
> section. OF flag is cleared. AF and PF flags are undefined.
