# MOV -- Move to/from Debug Registers

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-35.

## Description

> Moves the contents of a debug register (DR0, DR1, DR2, DR3, DR4, DR5, DR6, or DR7) to a
> general-purpose register or vice versa. The operand size for these instructions is always 32
> bits in non-64-bit modes, regardless of the operand-size attribute. (See Section 20.2, "Debug
> Registers", of the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3A,
> for a detailed description of the flags and fields in the debug registers.)

## Flags affected

> The OF, SF, ZF, AF, PF, and CF flags are undefined.
