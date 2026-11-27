# BSWAP -- Byte Swap

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-111.

## Description

> Reverses the byte order of a 32-bit or 64-bit (destination) register. This instruction is
> provided for converting little-endian values to big-endian format and vice versa. To swap bytes
> in a word value (16-bit register), use the XCHG instruction. When the BSWAP instruction
> references a 16-bit register, the result is undefined.

## Flags affected

> None.
