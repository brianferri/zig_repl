# HRESET -- History Reset

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-440.

## Description

> Requests the processor to selectively reset selected components of hardware history maintained
> by the current logical processor. HRESET operation is controlled by the implicit EAX operand. The
> value of the explicit imm8 operand is ignored. This instruction can only be executed at privilege
> level 0.

## Flags affected

> None.
