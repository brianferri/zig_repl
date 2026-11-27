# PSHUFD -- Shuffle Packed Doublewords

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-426.

## Description

> Copies doublewords from source operand (second operand) and inserts them in the destination
> operand (first operand) at the locations selected with the order operand (third operand). Figure
> 4-16 shows the operation of the 256-bit VPSHUFD instruction and the encoding of the order
> operand. Each 2-bit field in the order operand selects the contents of one doubleword location
> within a 128-bit lane and copy to the target element in the destination operand. For example,
> bits 0 and 1 of the order operand targets the first doubleword element in the low and high
> 128-bit lane of the destination operand for 256-bit VPSHUFD. The encoded value of bits 1:0 of
> the order operand (see the field encoding in Figure 4-16) determines which doubleword element
> (from the respective 128-bit lane) of the source operand will be copied to doubleword 0 of the
> destination operand.
