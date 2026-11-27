# LEAVE -- High Level Procedure Exit

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-550.

## Description

> Releases the stack frame set up by an earlier ENTER instruction. The LEAVE instruction copies the
> frame pointer (in the EBP register) into the stack pointer register (ESP), which releases the
> stack space allocated to the stack frame. The old frame pointer (the frame pointer for the
> calling procedure that was saved by the ENTER instruction) is then popped from the stack into the
> EBP register, restoring the calling procedure's stack frame.

## Flags affected

> None.
