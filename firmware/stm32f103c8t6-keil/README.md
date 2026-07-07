# STM32 Firmware

Target MCU: STM32F103C8T6

The firmware receives UART packets from the FPGA, parses PIR and ultrasonic sensor data, prints the latest readings on a 16x2 I2C LCD, and drives LED/buzzer outputs according to distance and motion conditions.

## Main Behavior

- USART1 receives FPGA packets at 115200 baud.
- `0x00`, `0x01`, `0x10`, and `0x11` update the PIR states.
- `0x02` and `0x03` identify ultrasonic sensor 1 and sensor 2 frames.
- Distance values are shown as `S1` and `S2` on the LCD.
- PIR states are shown as `PIR1` and `PIR2` on the LCD.
- LEDs and buzzers are updated continuously by `feedback_system()`.

Open `proje_1.uvprojx` with Keil uVision to build the firmware.
