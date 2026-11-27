# PSHUFHW -- Shuffle Packed High Words

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-430.

## Description

> Copies words from the high quadword of a 128-bit lane of the source operand and inserts them in
> the high quadword of the destination operand at word locations (of the respective lane) selected
> with the immediate operand. This 256-bit operation is similar to the in-lane operation used by
> the 256-bit VPSHUFD instruction, which is illustrated in Figure 4-16. For 128-bit operation, only
> the low 128-bit lane is operative. Each 2-bit field in the immediate operand selects the contents
> of one word location in the high quadword of the destination operand. The binary encodings of
> the immediate operand fields select words (0, 1, 2 or 3, 4) from the high quadword of the source
> operand to be copied to the destination operand. The low quadword of the source operand is
> copied to the low quadword of the destination operand, for each 128-bit lane.
