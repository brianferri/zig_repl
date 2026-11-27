# IRET/IRETD/IRETQ -- Interrupt Return

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-490.

## Description

> Returns program control from an exception or interrupt handler to a program or procedure that was
> interrupted by an exception, an external interrupt, or a software-generated interrupt. These
> instructions are also used to perform a return from a nested task. (A nested task is created when
> a CALL instruction is used to initiate a task switch or when an interrupt or exception causes a
> task switch to an interrupt or exception handler.) See the section titled "Task Linking" in
> Chapter 10 of the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3A.

## Flags affected

> All the flags and fields in the EFLAGS register are potentially modified, depending on the mode
> of operation of the processor. If performing a return from a nested task to a previous task, the
> EFLAGS register will be modified according to the EFLAGS image stored in the previous task's TSS.
