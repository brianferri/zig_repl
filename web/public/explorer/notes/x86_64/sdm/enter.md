# ENTER -- Make Stack Frame for Procedure Parameters

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-295.

## Description

> Creates a stack frame (comprising of space for dynamic storage and 1-32 frame pointer storage)
> for a procedure. The first operand (imm16) specifies the size of the dynamic storage in the stack
> frame (that is, the number of bytes of dynamically allocated on the stack for the procedure). The
> second operand (imm8) gives the lexical nesting level (0 to 31) of the procedure. The nesting
> level (imm8 mod 32) and the OperandSize attribute determine the size in bytes of the storage
> space for frame pointers.

## Flags affected

> None.
