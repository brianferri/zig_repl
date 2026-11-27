# MOV -- Move to/from Control Registers

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-32.

## Description

> Moves the contents of a control register (CR0, CR2, CR3, CR4, or CR8) to a general-purpose
> register or the contents of a general-purpose register to a control register. The operand size
> for these instructions is always 32 bits in non-64-bit modes, regardless of the operand-size
> attribute. On a 64-bit capable processor, an execution of MOV to CR outside of 64-bit mode zeros
> the upper 32 bits of the control register. (See "Control Registers" in Chapter 2 of the Intel(R)
> 64 and IA-32 Architectures Software Developer's Manual, Volume 3A, for a detailed description of
> the flags and fields in the control registers.) This instruction can be executed only when the
> current privilege level is 0.

## Flags affected

> The OF, SF, ZF, AF, PF, and CF flags are undefined.
