# FXRSTOR -- Restore x87 FPU, MMX, XMM, and MXCSR State

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-409.

## Description

> Reloads the x87 FPU, MMX technology, XMM, and MXCSR registers from the 512-byte memory image
> specified in the source operand. This data should have been written to memory previously using
> the FXSAVE instruction, and in the same format as required by the operating modes. The first byte
> of the data should be located on a 16-byte boundary. There are three distinct layouts of the
> FXSAVE state map: one for legacy and compatibility mode, a second format for 64-bit mode
> FXSAVE/FXRSTOR with REX.W=0, and the third format is for 64-bit mode with FXSAVE64/FXRSTOR64.
> Table 3-45 shows the layout of the legacy/compatibility mode state information in memory and
> describes the fields in the memory image for the FXRSTOR and FXSAVE instructions. Table 3-48
> shows the layout of the 64-bit mode state information when REX.W is set (FXSAVE64/FXRSTOR64).
> Table 3-49 shows the layout of the 64-bit mode state information when REX.W is clear
> (FXSAVE/FXRSTOR).
