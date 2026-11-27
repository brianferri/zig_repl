# IDIV -- Signed Divide

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-448.

## Description

> Divides the (signed) value in the AX, DX:AX, or EDX:EAX (dividend) by the source operand
> (divisor) and stores the result in the AX (AH:AL), DX:AX, or EDX:EAX registers. The source
> operand can be a general-purpose register or a memory location. The action of this instruction
> depends on the operand size (dividend/divisor).

## Flags affected

> The CF, OF, SF, ZF, AF, and PF flags are undefined.
