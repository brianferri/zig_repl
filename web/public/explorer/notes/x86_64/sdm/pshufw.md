# PSHUFW -- Shuffle Packed Words

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-436.

## Description

> Copies words from the source operand (second operand) and inserts them in the destination operand
> (first operand) at word locations selected with the order operand (third operand). This
> operation is similar to the operation used by the PSHUFD instruction, which is illustrated in
> Figure 4-16. For the PSHUFW instruction, each 2-bit field in the order operand selects the
> contents of one word location in the destination operand. The encodings of the order operand
> fields select words from the source operand to be copied to the destination operand.

## Flags affected

> None.
