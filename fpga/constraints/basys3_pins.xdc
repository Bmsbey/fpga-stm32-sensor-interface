# Basys 3 clock and reset
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]

# Reset input, mapped to Basys 3 SW0 in this setup.
set_property PACKAGE_PIN V17 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

# UART TX from FPGA to STM32 RX, JA pin 1.
set_property PACKAGE_PIN J1 [get_ports UART_out]
set_property IOSTANDARD LVCMOS33 [get_ports UART_out]

# Ultrasonic sensor 1, JA pins 2 and 3.
set_property PACKAGE_PIN L2 [get_ports trig_out_1]
set_property IOSTANDARD LVCMOS33 [get_ports trig_out_1]
set_property PACKAGE_PIN J2 [get_ports echo_1]
set_property IOSTANDARD LVCMOS33 [get_ports echo_1]

# Ultrasonic sensor 2, JA pins 4 and 7.
set_property PACKAGE_PIN G2 [get_ports trig_out_2]
set_property IOSTANDARD LVCMOS33 [get_ports trig_out_2]
set_property PACKAGE_PIN H1 [get_ports echo_2]
set_property IOSTANDARD LVCMOS33 [get_ports echo_2]

# PIR sensor digital outputs, JA pins 8 and 9.
set_property PACKAGE_PIN K2 [get_ports PIR_1]
set_property IOSTANDARD LVCMOS33 [get_ports PIR_1]
set_property PACKAGE_PIN H2 [get_ports PIR_2]
set_property IOSTANDARD LVCMOS33 [get_ports PIR_2]
