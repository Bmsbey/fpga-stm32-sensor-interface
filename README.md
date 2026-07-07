# FPGA-STM32 Sensor Interface

This project implements an FPGA-assisted sensor interface using a Digilent Basys 3 board and an STM32F103C8T6 microcontroller. The FPGA reads two HC-SR04 ultrasonic sensors and two PIR motion sensors, packages the measurements through an FSM, and sends the data to the STM32 over UART at 115200 baud. The STM32 parses the incoming packets, updates a 16x2 I2C LCD, and drives LEDs and buzzers according to distance and motion conditions.

![Breadboard demo](assets/breadboard-demo.jpeg)

## Hardware

- FPGA board: Digilent Basys 3
- Microcontroller: STM32F103C8T6
- Display: 16x2 I2C LCD
- Distance sensors: 2x HC-SR04 ultrasonic sensor
- Motion sensors: 2x common HC-SR501-style PIR module
- Output devices: status LEDs and buzzers
- FPGA-to-STM32 link: UART TX from FPGA to STM32 RX, 115200 baud

## System Flow

```mermaid
flowchart LR
    PIR1[PIR 1] --> FPGA[Basys 3 FPGA]
    PIR2[PIR 2] --> FPGA
    US1[HC-SR04 1] --> FPGA
    US2[HC-SR04 2] --> FPGA
    FPGA -- UART 115200 baud --> STM32[STM32F103C8T6]
    STM32 --> LCD[16x2 I2C LCD]
    STM32 --> LEDS[LED indicators]
    STM32 --> BUZZERS[Buzzers]
```

## Repository Structure

```text
fpga/
  src/              VHDL modules for the Basys 3 sensor and UART system
  sim/              VHDL testbenches
  constraints/      Basys 3 pin constraints
firmware/
  stm32f103c8t6-keil/
                    STM32 firmware and Keil project files
hardware/
  altium/           Altium schematic, PCB, and custom libraries
  gerber/           PCB manufacturing Gerber files and original Gerber zip
assets/
  breadboard-demo.jpeg
docs/
  uart-protocol.md
```

## FPGA Design

The FPGA design is built around `top_module.vhd`. It instantiates:

- `baud_rate_generator.vhd` for 115200 baud tick generation from the Basys 3 100 MHz clock
- `UART.vhd` for byte-wise UART transmission
- `ultrasonic_sensor.vhd` for HC-SR04 trigger/echo measurement
- `PIR.vhd` for PIR warm-up, filtering, and stable motion detection
- A top-level FSM that sends PIR state first, then ultrasonic sensor 1 and sensor 2 data

Basys 3 pin assignments are in `fpga/constraints/basys3_pins.xdc`.

## STM32 Firmware

The STM32 firmware receives UART data through USART1, parses sensor IDs and payload bytes, prints the latest values to the I2C LCD, and activates outputs based on simple thresholds:

- Distance between 31 cm and 100 cm: warning LED
- Distance at or below 30 cm: danger LED and buzzer
- PIR detection: PIR status LED

The firmware source is in `firmware/stm32f103c8t6-keil/project.c`.

## PCB

The hardware was first verified on a breadboard. An Altium PCB version was then designed with the required schematic symbols, footprints, PCB layout, and Gerber manufacturing output. The Gerber files are included, but the PCB has not been physically fabricated yet.

## UART Packet Format

The FPGA sends one-byte PIR states and three-byte ultrasonic frames. Details are documented in `docs/uart-protocol.md`.

## Notes

- HC-SR04 echo is commonly 5 V; when connecting to a 3.3 V FPGA input, use appropriate level shifting or protection.
- The current board design and firmware reflect the tested breadboard prototype.
- PCB fabrication has not yet been validated on a manufactured board.
