# MOVS/MOVSB/MOVSW/MOVSD/MOVSQ -- Move Data From String to String

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-104.

## Description

> Moves the byte, word, or doubleword specified with the second operand (source operand) to the
> location specified with the first operand (destination operand). Both the source and destination
> operands are located in memory. The address of the source operand is read from the DS:ESI or the
> DS:SI registers (depending on the address-size attribute of the instruction, 32 or 16,
> respectively). The address of the destination operand is read from the ES:EDI or the ES:DI
> registers (again depending on the address-size attribute of the instruction). The DS segment may
> be overridden with a segment override prefix, but the ES segment cannot be overridden.

## Flags affected

> None.
