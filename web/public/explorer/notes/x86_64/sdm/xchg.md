# XCHG -- Exchange Register/Memory With Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 6-32.

## Description

> Exchanges the contents of the destination (first) and source (second) operands. The operands can
> be two general-purpose registers or a register and a memory location. If a memory operand is
> referenced, the processor's locking protocol is automatically implemented for the duration of
> the exchange operation, regardless of the presence or absence of the LOCK prefix or of the value
> of the IOPL. (See the LOCK prefix description in this chapter for more information on the locking
> protocol.)

## Flags affected

> None.
