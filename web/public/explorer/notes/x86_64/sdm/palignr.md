# PALIGNR -- Packed Align Right

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-216.

## Description

> (V)PALIGNR concatenates the destination operand (the first operand) and the source operand (the
> second operand) into an intermediate composite, shifts the composite at byte granularity to the
> right by a constant immediate, and extracts the right-aligned result into the destination. The
> first and the second operands can be an MMX, XMM or a YMM register. The immediate value is
> considered unsigned. Immediate shift counts larger than the 2L (i.e., 32 for 128-bit operands,
> or 16 for 64-bit operands) produce a zero result. Both operands can be MMX registers, XMM
> registers or YMM registers. When the source operand is a 128-bit memory operand, the operand
> must be aligned on a 16-byte boundary or a general-protection exception (#GP) will be generated.
