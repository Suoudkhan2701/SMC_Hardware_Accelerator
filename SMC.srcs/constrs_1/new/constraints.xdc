## Basys3 100 MHz clock
set_property PACKAGE_PIN W5 [get_ports clk_100MHz]
set_property IOSTANDARD LVCMOS33 [get_ports clk_100MHz]
create_clock -period 10.0 [get_ports clk_100MHz] -name sys_clk_100MHz

## Reset input (map to BTNU button for example)
set_property PACKAGE_PIN U18 [get_ports reset_rtl_0]
set_property IOSTANDARD LVCMOS33 [get_ports reset_rtl_0]