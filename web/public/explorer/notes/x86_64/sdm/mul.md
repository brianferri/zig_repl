# MUL -- Unsigned Multiply

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-140.

## Description

> Performs an unsigned multiplication of the first operand (destination operand) and the second
> operand (source operand) and stores the result in the destination operand. The destination
> operand is an implied operand located in register AL, AX or EAX (depending on the size of the
> operand); the source operand is located in a general-purpose register or a memory location. The
> action of this instruction and the location of the result depends on the opcode and the operand
> size as shown in Table 4-9.

## Flags affected

> The OF and CF flags are set to 0 if the upper half of the result is 0; otherwise, they are set
> to 1. The SF, ZF, AF, and PF flags are undefined.
