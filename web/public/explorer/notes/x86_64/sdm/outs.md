# OUTS/OUTSB/OUTSW/OUTSD -- Output String to Port

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-173.

## Description

> Copies data from the source operand (second operand) to the I/O port specified with the
> destination operand (first operand). The source operand is a memory location, the address of
> which is read from either the DS:SI, DS:ESI or the RSI registers (depending on the address-size
> attribute of the instruction, 16, 32 or 64, respectively). (The DS segment may be overridden
> with a segment override prefix.) The destination operand is an I/O port address (from 0 to
> 65,535) that is read from the DX register. The size of the I/O port being accessed (that is, the
> size of the source and destination operands) is determined by the opcode for an 8-bit I/O port
> or by the operand-size attribute of the instruction for a 16- or 32-bit I/O port.

## Flags affected

> None.
