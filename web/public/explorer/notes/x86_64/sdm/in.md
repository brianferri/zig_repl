# IN -- Input From Port

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-455.

## Description

> Copies the value from the I/O port specified with the second operand (source operand) to the
> destination operand (first operand). The source operand can be a byte-immediate or the DX
> register; the destination operand can be register AL, AX, or EAX, depending on the size of the
> port being accessed (8, 16, or 32 bits, respectively). Using the DX register as a source operand
> allows I/O port addresses from 0 to 65,535 to be accessed; using a byte immediate allows I/O port
> addresses 0 to 255 to be accessed.

## Flags affected

> None.
