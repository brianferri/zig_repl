# BTC -- Bit Test and Complement

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-114.

## Description

> Selects the bit in a bit string (specified with the first operand, called the bit base) at the
> bit-position designated by the bit offset operand (second operand), stores the value of the bit
> in the CF flag, and complements the selected bit in the bit string. The bit base operand can be a
> register or a memory location; the bit offset operand can be a register or an immediate value:

> If the bit base operand specifies a register, the instruction takes the modulo 16, 32, or 64 of
> the bit offset operand (modulo size depends on the mode and register size; 64-bit operands are
> available only in 64-bit mode). This allows any bit position to be selected.

> If the bit base operand specifies a memory location, the operand represents the address of the
> byte in memory that contains the bit base (bit 0 of the specified byte) of the bit string. The
> range of the bit position that can be referenced by the offset operand depends on the operand
> size.

## Flags affected

> The CF flag contains the value of the selected bit before it is complemented. The ZF flag is
> unaffected. The OF, SF, AF, and PF flags are undefined.
