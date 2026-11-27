# INT n/INTO/INT3/INT1 -- Call to Interrupt Procedure

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-467.

## Description

> The INT n instruction generates a call to the interrupt or exception handler specified with the
> destination operand (see the section titled "Interrupts and Exceptions" in Chapter 6 of the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 1). The destination
> operand specifies a vector from 0 to 255, encoded as an 8-bit unsigned intermediate value. Each
> vector provides an index to a gate descriptor in the IDT. The first 32 vectors are reserved by
> Intel for system use. Some of these vectors are used for internally generated exceptions.

## Flags affected

> The EFLAGS register is pushed onto the stack. The IF, TF, NT, AC, RF, and VM flags may be
> cleared, depending on the mode of operation of the processor when the INT instruction is executed
> (see the "Operation" section). If the interrupt uses a task gate, any flags may be set or
> cleared, controlled by the EFLAGS image in the new task's TSS.
