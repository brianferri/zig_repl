# CMPXCHG8B/CMPXCHG16B -- Compare and Exchange Bytes

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-196.

## Description

> Compares the 64-bit value in EDX:EAX (or 128-bit value in RDX:RAX if operand size is 128 bits)
> with the operand (destination operand). If the values are equal, the 64-bit value in ECX:EBX (or
> 128-bit value in RCX:RBX) is stored in the destination operand. Otherwise, the value in the
> destination operand is loaded into EDX:EAX (or RDX:RAX). The destination operand is an 8-byte
> memory location (or 16-byte memory location if operand size is 128 bits). For the EDX:EAX and
> ECX:EBX register pairs, EDX and ECX contain the high-order 32 bits and EAX and EBX contain the
> low-order 32 bits of a 64-bit value. For the RDX:RAX and RCX:RBX register pairs, RDX and RCX
> contain the high-order 64 bits and RAX and RBX contain the low-order 64bits of a 128-bit value.

## Flags affected

> The ZF flag is set if the destination operand and EDX:EAX are equal; otherwise it is cleared. The
> CF, PF, AF, SF, and OF flags are unaffected.
