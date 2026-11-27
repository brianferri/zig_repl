# LGDT/LIDT -- Load Global/Interrupt Descriptor Table Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-553.

## Description

> Loads the values in the source operand into the global descriptor table register (GDTR) or the
> interrupt descriptor table register (IDTR). The source operand specifies a 6-byte memory location
> that contains the base address (a linear address) and the limit (size of table in bytes) of the
> global descriptor table (GDT) or the interrupt descriptor table (IDT). If operand-size attribute
> is 32 bits, a 16-bit limit (lower 2 bytes of the 6-byte data operand) and a 32-bit base address
> (upper 4 bytes of the data operand) are loaded into the register. If the operand-size attribute
> is 16 bits, a 16-bit limit (lower 2 bytes) and a 24-bit base address (third, fourth, and fifth
> byte) are loaded. Here, the high-order byte of the operand is not used and the high-order byte of
> the base address in the GDTR or IDTR is filled with zeros.

## Flags affected

> None.
