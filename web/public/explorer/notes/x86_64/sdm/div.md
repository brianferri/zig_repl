# DIV -- Unsigned Divide

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-264.

## Description

> Divides unsigned the value in the AX, DX:AX, EDX:EAX, or RDX:RAX registers (dividend) by the
> source operand (divisor) and stores the result in the AX (AH:AL), DX:AX, EDX:EAX, or RDX:RAX
> registers. The source operand can be a general-purpose register or a memory location. The action
> of this instruction depends on the operand size (dividend/divisor). Division using 64-bit operand
> is available only in 64-bit mode.

## Flags affected

> The CF, OF, SF, ZF, AF, and PF flags are undefined.
