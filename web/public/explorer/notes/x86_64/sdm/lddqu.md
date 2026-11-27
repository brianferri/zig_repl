# LDDQU -- Load Unaligned Integer 128 Bits

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-537.

## Description

> The instruction is functionally similar to (V)MOVDQU ymm/xmm, m256/m128 for loading from memory.
> That is: 32/16 bytes of data starting at an address specified by the source memory operand
> (second operand) are fetched from memory and placed in a destination register (first operand).
> The source operand need not be aligned on a 32/16-byte boundary. Up to 64/32 bytes may be loaded
> from memory; this is implementation dependent.
