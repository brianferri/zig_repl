# STOS/STOSB/STOSW/STOSD/STOSQ -- Store String

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-677.

## Description

> In non-64-bit and default 64-bit mode; stores a byte, word, or doubleword from the AL, AX, or EAX
> register (respectively) into the destination operand. The destination operand is a memory
> location, the address of which is read from either the ES:EDI or ES:DI register (depending on the
> address-size attribute of the instruction and the mode of operation). The ES segment cannot be
> overridden with a segment override prefix.

## Flags affected

> None.
