# FPGA Project

Target board: Digilent Basys 3

The VHDL design reads two HC-SR04 ultrasonic sensors and two PIR sensors, then transmits parsed sensor states to the STM32 using UART at 115200 baud.

## Main Files

- `src/top_module.vhd`: top-level FSM and module integration
- `src/baud_rate_generator.vhd`: 115200 baud tick generator for a 100 MHz clock
- `src/UART.vhd`: UART transmitter
- `src/ultrasonic_sensor.vhd`: HC-SR04 trigger/echo measurement
- `src/PIR.vhd`: PIR warm-up and stable detection logic
- `constraints/basys3_pins.xdc`: Basys 3 pin mapping
- `create_project.tcl`: minimal Vivado project creation script
- `sim/`: UART, baud generator, and ultrasonic testbenches

Open the VHDL sources in Vivado, add the constraint file, and set `top_module` as the top entity. Alternatively, run `source create_project.tcl` from this folder in the Vivado Tcl console.
