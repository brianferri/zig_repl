# XLAT/XLATB -- Table Look-up Translation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 6-38.

## Description

> Locates a byte entry in a table in memory, using the contents of the AL register as a table
> index, then copies the contents of the table entry back into the AL register. The index in the AL
> register is treated as an unsigned integer. The XLAT and XLATB instructions get the base address
> of the table in memory from either the DS:EBX or the DS:BX registers (depending on the
> address-size attribute of the instruction, 32 or 16, respectively). (The DS segment may be
> overridden with a segment override prefix.)

## Flags affected

> None.
