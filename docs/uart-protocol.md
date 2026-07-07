# UART Protocol

The FPGA sends sensor data to the STM32 over UART at 115200 baud, 8 data bits, no parity, and 1 stop bit.

## PIR State Byte

The PIR state is sent as a single byte:

| Byte | Meaning |
| --- | --- |
| `0x00` | PIR1 = 0, PIR2 = 0 |
| `0x01` | PIR1 = 0, PIR2 = 1 |
| `0x10` | PIR1 = 1, PIR2 = 0 |
| `0x11` | PIR1 = 1, PIR2 = 1 |

## Ultrasonic Frames

Each ultrasonic measurement is sent as a three-byte frame:

| Byte 0 | Byte 1 | Byte 2 | Meaning |
| --- | --- | --- | --- |
| `0x02` | High byte | Low byte | Ultrasonic sensor 1 distance |
| `0x03` | High byte | Low byte | Ultrasonic sensor 2 distance |

Distance is reconstructed on the STM32 as:

```c
uint16_t value = ((uint16_t)high_byte << 8) | low_byte;
```

The STM32 caps received distance values above 400 to 400.

## Transmission Cycle

The top-level FPGA FSM cycles through:

1. Send the combined PIR state byte.
2. Trigger and measure ultrasonic sensor 1.
3. Send sensor 1 ID and 16-bit distance.
4. Wait briefly.
5. Trigger and measure ultrasonic sensor 2.
6. Send sensor 2 ID and 16-bit distance.
7. Wait briefly, then repeat.
