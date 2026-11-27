# `adox` -- Unsigned Integer **Ad**dition With **O**verflow Flag (**X**)

[ADOX -- Unsigned Integer Addition of Two Operands With Overflow Flag](sdm/adox.md)

## Opcodes

| Opcode                 | Instruction       | CPUID | Description                                                |
| ---------------------- | ----------------- | ----- | ---------------------------------------------------------- |
| `F3 0F 38 F6 /r`       | `ADOX r32, r/m32` | ADX   | Unsigned addition of r32 with OF, r/m32 to r32, writes OF. |
| `F3 REX.w 0F 38 F6 /r` | `ADOX r64, r/m64` | ADX   | Unsigned addition of r64 with OF, r/m64 to r64, writes OF. |

The entry title gives Addition With Overflow Flag; the SDM doesn't spell out the X. Its flags
section says it updates OF and leaves CF, SF, ZF, AF and PF unmodified, which lets a chain of ADOX
run beside a chain of [`adcx`](adcx.md), which carries through CF. Here OF holds an unsigned carry.

Starting from CF=1 and OF=0, with `ebx = 0` and `edx = 1`, one ADCX and one ADOX each carry through
their own flag:

```
                         eax          ecx    CF   OF
before            0xffffffff   0xffffffff     1    0
adcx eax, ebx     0x00000000                  1    0
adox ecx, edx                  0x00000000     1    1
```

ADOX adds OF in and writes its carry out of bit 31 back to OF, and CF stays as it was for the ADCX
beside it.

## Related

- [`adcx`](adcx.md) -- adds with the carry in CF.
- [`adc`](adc.md) -- adds with CF, writing all the arithmetic flags.
- [`mulx`](mulx.md) -- multiplies, leaving the flags unaffected, to interleave with these.
