# `in` -- **In**put From Port

[IN -- Input From Port](sdm/in.md)

## Opcodes

| Opcode  | Instruction    | Description                                      |
| ------- | -------------- | ------------------------------------------------ |
| `E4 ib` | `IN AL, imm8`  | Input byte from imm8 I/O port address into AL.   |
| `E5 ib` | `IN AX, imm8`  | Input word from imm8 I/O port address into AX.   |
| `E5 ib` | `IN EAX, imm8` | Input dword from imm8 I/O port address into EAX. |
| `EC`    | `IN AL,DX`     | Input byte from I/O port in DX into AL.          |
| `ED`    | `IN AX,DX`     | Input word from I/O port in DX into AX.          |
| `ED`    | `IN EAX,DX`    | Input doubleword from I/O port in DX into EAX.   |

## Related

- [`out`](out.md) -- writes to a port.
- [`ins`](ins.md) -- reads from a port into memory.
