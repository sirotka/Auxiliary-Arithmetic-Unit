## Clock
create_clock -period 10.000 -name clk [get_ports clk]

## Clock pin
# set_property PACKAGE_PIN <PIN> [get_ports clk]
# set_property IOSTANDARD LVCMOS33 [get_ports clk]

## Reset
# set_property PACKAGE_PIN <PIN> [get_ports rst_in]
# set_property IOSTANDARD LVCMOS33 [get_ports rst_in]

## SPI SCLK
# set_property PACKAGE_PIN <PIN> [get_ports SCLK]
# set_property IOSTANDARD LVCMOS33 [get_ports SCLK]

## SPI Chip Select
# set_property PACKAGE_PIN <PIN> [get_ports CS_b]
# set_property IOSTANDARD LVCMOS33 [get_ports CS_b]

## SPI MOSI
# set_property PACKAGE_PIN <PIN> [get_ports MOSI]
# set_property IOSTANDARD LVCMOS33 [get_ports MOSI]

## SPI MISO
# set_property PACKAGE_PIN <PIN> [get_ports MISO]
# set_property IOSTANDARD LVCMOS33 [get_ports MISO]