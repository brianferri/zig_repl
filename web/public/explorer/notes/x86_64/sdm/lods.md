# LODS/LODSB/LODSW/LODSD/LODSQ -- Load String

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-567.

## Description

> Loads a byte, word, or doubleword from the source operand into the AL, AX, or EAX register,
> respectively. The source operand is a memory location, the address of which is read from the
> DS:ESI or the DS:SI registers (depending on the address-size attribute of the instruction, 32 or
> 16, respectively). The DS segment may be overridden with a segment override prefix.

## Flags affected

> None.
