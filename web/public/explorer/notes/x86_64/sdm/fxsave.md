# FXSAVE -- Save x87 FPU, MMX Technology, and SSE State

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-412.

## Description

> Saves the current state of the x87 FPU, MMX technology, XMM, and MXCSR registers to a 512-byte
> memory location specified in the destination operand. The content layout of the 512 byte region
> depends on whether the processor is operating in non-64-bit operating modes or 64-bit sub-mode of
> IA-32e mode.
