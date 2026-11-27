# FSTENV/FNSTENV -- Store x87 FPU Environment

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-390.

## Description

> Saves the current FPU operating environment at the memory location specified with the destination
> operand, and then masks all floating-point exceptions. The FPU operating environment consists of
> the FPU control word, status word, tag word, instruction pointer, data pointer, and last opcode.
> Figures 8-9 through 8-12 in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual,
> Volume 1, show the layout in memory of the stored environment, depending on the operating mode of
> the processor (protected or real) and the current operand-size attribute (16-bit or 32-bit). In
> virtual-8086 mode, the real mode layouts are used.

## FPU flags affected

> The C0, C1, C2, and C3 are undefined.
