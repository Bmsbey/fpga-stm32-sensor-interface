create_project UART_Com ./vivado_project -part xc7a35tcpg236-1

add_files [glob ./src/*.vhd]
add_files -fileset constrs_1 ./constraints/basys3_pins.xdc
set_property top top_module [current_fileset]

update_compile_order -fileset sources_1
