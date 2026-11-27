# CWD/CDQ/CQO -- Convert Word to Doubleword/Convert Doubleword to Quadword

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-257.

## Description

> Doubles the size of the operand in register AX, EAX, or RAX (depending on the operand size) by
> means of sign extension and stores the result in registers DX:AX, EDX:EAX, or RDX:RAX,
> respectively. The CWD instruction copies the sign (bit 15) of the value in the AX register into
> every bit position in the DX register. The CDQ instruction copies the sign (bit 31) of the value
> in the EAX register into every bit position in the EDX register. The CQO instruction (available
> in 64-bit mode only) copies the sign (bit 63) of the value in the RAX register into every bit
> position in the RDX register.

## Flags affected

> None.
