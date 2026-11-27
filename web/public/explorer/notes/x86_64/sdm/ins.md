# INS/INSB/INSW/INSD -- Input from Port to String

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-464.

## Description

> Copies the data from the I/O port specified with the source operand (second operand) to the
> destination operand (first operand). The source operand is an I/O port address (from 0 to 65,535)
> that is read from the DX register. The destination operand is a memory location, the address of
> which is read from either the ES:DI, ES:EDI or the RDI registers (depending on the address-size
> attribute of the instruction, 16, 32 or 64, respectively). (The ES segment cannot be overridden
> with a segment override prefix.) The size of the I/O port being accessed (that is, the size of
> the source and destination operands) is determined by the opcode for an 8-bit I/O port or by the
> operand-size attribute of the instruction for a 16- or 32-bit I/O port.

## Flags affected

> None.
