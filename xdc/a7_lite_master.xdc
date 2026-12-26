###############################################################################
#
#  Project : A7-LITE-xdc
#  File    : a7_lite_master.xdc
#
#  Author     : Alessandro Orlando
#  Repository : https://github.com/aleiei/A7-LITE-xdc
#
#  SPDX-License-Identifier: AGPL-3.0-or-later
#
#------------------------------------------------------------------------------
# Description
#------------------------------------------------------------------------------
#
# Master XDC constraints file for the MicroPhase A7 Lite FPGA development
# board family.
#
# This file provides pin assignments and I/O constraints for on-board
# peripherals and expansion connectors. It is intended to serve as a reusable
# reference for FPGA projects targeting the A7 Lite family.
#
#------------------------------------------------------------------------------
# Supported Boards
#------------------------------------------------------------------------------
#
#   • A7 Lite 35T   (XC7A35T-2FGG484)
#   • A7 Lite 100T  (XC7A100T-2FGG484)
#   • A7 Lite 200T  (XC7A200T-2FBG484)
#
# The 35T and 100T variants share the FGG484 package pinout. The 200T uses the
# compatible FBG484 package and should be verified against the corresponding
# board schematic before reusing these constraints.
#
#------------------------------------------------------------------------------
# Organization
#------------------------------------------------------------------------------
#
# Sections are grouped by peripheral:
#
#   • Clock
#   • Reset
#   • LEDs
#   • Push Buttons
#   • UART (CH340)
#   • QSPI Flash
#   • DDR3 SDRAM
#   • HDMI
#   • Ethernet (RTL8211F)
#   • MicroSD
#   • EEPROM
#   • GPIO Header JP1
#   • GPIO Header JP2
#
###############################################################################

## -----------------------------------------------------------------------------
## System clock
## -----------------------------------------------------------------------------
# set_property PACKAGE_PIN J19 [get_ports CLK_50M]
# set_property IOSTANDARD LVCMOS33 [get_ports CLK_50M]
# create_clock -name clk_50m -period 10.000 [get_ports CLK_50M]
set_property -dict {PACKAGE_PIN J19 IOSTANDARD LVCMOS33} [get_ports clk_i]
create_clock -name clk_50m -period 10.000 [get_ports clk_i]

## -----------------------------------------------------------------------------
## User LEDs / Keys / Reset
## -----------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN M18 IOSTANDARD LVCMOS33} [get_ports {led_o[0]}]
set_property -dict {PACKAGE_PIN N18 IOSTANDARD LVCMOS33} [get_ports {led_o[1]}]

set_property -dict {PACKAGE_PIN AA1 IOSTANDARD LVCMOS33} [get_ports {sw_i[0]}]
set_property -dict {PACKAGE_PIN W1  IOSTANDARD LVCMOS33} [get_ports {sw_i[1]}]
set_property PULLUP true [get_ports {sw_i[0], sw_i[1]}]

# ## K3 reset key from schematic page 4
set_property -dict {PACKAGE_PIN L18 IOSTANDARD LVCMOS33} [get_ports resetn_i]
set_property PULLUP true [get_ports resetn_i]

# set_property PACKAGE_PIN M18 [get_ports LED1]
# set_property PACKAGE_PIN N18 [get_ports LED2]
# set_property IOSTANDARD LVCMOS33 [get_ports {LED1 LED2}]

# set_property PACKAGE_PIN AA1 [get_ports KEY1]
# set_property PACKAGE_PIN W1  [get_ports KEY2]
# set_property IOSTANDARD LVCMOS33 [get_ports {KEY1 KEY2}]
# set_property PULLUP true [get_ports {KEY1 KEY2}]

# ## K3 reset key from schematic page 4
# set_property PACKAGE_PIN L18 [get_ports RESET]
# set_property IOSTANDARD LVCMOS33 [get_ports RESET]
# set_property PULLUP true [get_ports RESET]

## -----------------------------------------------------------------------------
## USB-UART (CH340E)
## -----------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN V2 IOSTANDARD LVCMOS33 } [get_ports { tx_o }]
set_property -dict { PACKAGE_PIN U2 IOSTANDARD LVCMOS33 } [get_ports { rx_i }]

# set_property PACKAGE_PIN V2 [get_ports UART_TX]
# set_property PACKAGE_PIN U2 [get_ports UART_RX]
# set_property IOSTANDARD LVCMOS33 [get_ports {UART_TX UART_RX}]

## -----------------------------------------------------------------------------
## QSPI flash (IS25LP128F)
## Note: QSPI_CLK uses dedicated CCLK pin. User mode access may require STARTUPE2.
## -----------------------------------------------------------------------------
# set_property PACKAGE_PIN L12 [get_ports QSPI_CLK]
# set_property PACKAGE_PIN P20 [get_ports QSPI_CS]
# set_property PACKAGE_PIN P22 [get_ports QSPI_DQ0]
# set_property PACKAGE_PIN R22 [get_ports QSPI_DQ1]
# set_property PACKAGE_PIN P21 [get_ports QSPI_DQ2]
# set_property PACKAGE_PIN R21 [get_ports QSPI_DQ3]
# set_property IOSTANDARD LVCMOS33 [get_ports {QSPI_CLK QSPI_CS QSPI_DQ0 QSPI_DQ1 QSPI_DQ2 QSPI_DQ3}]

## -----------------------------------------------------------------------------
## HDMI TX
## TMDS outputs are routed through series resistors/ESD to HDMI connector.
## -----------------------------------------------------------------------------
# set_property PACKAGE_PIN K21 [get_ports HDMI1_D0_P]
# set_property PACKAGE_PIN K22 [get_ports HDMI1_D0_N]
# set_property PACKAGE_PIN J20 [get_ports HDMI1_D1_P]
# set_property PACKAGE_PIN J21 [get_ports HDMI1_D1_N]
# set_property PACKAGE_PIN G17 [get_ports HDMI1_D2_P]
# set_property PACKAGE_PIN G18 [get_ports HDMI1_D2_N]
# set_property PACKAGE_PIN L19 [get_ports HDMI1_CLK_P]
# set_property PACKAGE_PIN L20 [get_ports HDMI1_CLK_N]
# set_property IOSTANDARD TMDS_33 [get_ports {HDMI1_D0_P HDMI1_D0_N HDMI1_D1_P HDMI1_D1_N HDMI1_D2_P HDMI1_D2_N HDMI1_CLK_P HDMI1_CLK_N}]

# set_property PACKAGE_PIN H13 [get_ports HDMI1_I2C_SCL]
# set_property PACKAGE_PIN G13 [get_ports HDMI1_I2C_SDA]
# set_property PACKAGE_PIN J15 [get_ports HDMI1_HPDN]
# set_property IOSTANDARD LVCMOS33 [get_ports {HDMI1_I2C_SCL HDMI1_I2C_SDA HDMI1_HPDN}]
# set_property PULLUP true [get_ports {HDMI1_I2C_SCL HDMI1_I2C_SDA HDMI1_HPDN}]

## -----------------------------------------------------------------------------
## On-board EEPROM I2C
## -----------------------------------------------------------------------------
# set_property PACKAGE_PIN H15 [get_ports EEPROM_I2C_SCL]
# set_property PACKAGE_PIN H17 [get_ports EEPROM_I2C_SDA]
# set_property IOSTANDARD LVCMOS33 [get_ports {EEPROM_I2C_SCL EEPROM_I2C_SDA}]
# set_property PULLUP true [get_ports {EEPROM_I2C_SCL EEPROM_I2C_SDA}]

## -----------------------------------------------------------------------------
## MicroSD
## -----------------------------------------------------------------------------
# set_property PACKAGE_PIN U7  [get_ports SD_CLK]
# set_property PACKAGE_PIN AA8 [get_ports SD_CMD]
# set_property PACKAGE_PIN Y7  [get_ports SD_DATA0]
# set_property PACKAGE_PIN W9  [get_ports SD_DATA1]
# set_property PACKAGE_PIN Y8  [get_ports SD_DATA2]
# set_property PACKAGE_PIN AB8 [get_ports SD_DATA3]
# set_property IOSTANDARD LVCMOS33 [get_ports {SD_CLK SD_CMD SD_DATA0 SD_DATA1 SD_DATA2 SD_DATA3}]
# set_property PULLUP true [get_ports {SD_CMD SD_DATA0 SD_DATA1 SD_DATA2 SD_DATA3}]
# set_property SLEW FAST [get_ports SD_CLK]

## -----------------------------------------------------------------------------
## DDR3 (MT41K256M16)
## Notes:
## - Intended as board-level pin template for MIG-style port naming.
## - DDR3_nCS is not routed from FPGA on this board revision.
## -----------------------------------------------------------------------------
# set_property PACKAGE_PIN P1 [get_ports DDR3_A0]
# set_property PACKAGE_PIN M6 [get_ports DDR3_A1]
# set_property PACKAGE_PIN K3 [get_ports DDR3_A2]
# set_property PACKAGE_PIN K4 [get_ports DDR3_A3]
# set_property PACKAGE_PIN M5 [get_ports DDR3_A4]
# set_property PACKAGE_PIN J6 [get_ports DDR3_A5]
# set_property PACKAGE_PIN N2 [get_ports DDR3_A6]
# set_property PACKAGE_PIN K6 [get_ports DDR3_A7]
# set_property PACKAGE_PIN P2 [get_ports DDR3_A8]
# set_property PACKAGE_PIN L1 [get_ports DDR3_A9]
# set_property PACKAGE_PIN M2 [get_ports DDR3_A10]
# set_property PACKAGE_PIN P6 [get_ports DDR3_A11]
# set_property PACKAGE_PIN L4 [get_ports DDR3_A12]
# set_property PACKAGE_PIN L5 [get_ports DDR3_A13]
# set_property PACKAGE_PIN N5 [get_ports DDR3_A14]

# set_property PACKAGE_PIN J4 [get_ports DDR3_BA0]
# set_property PACKAGE_PIN R1 [get_ports DDR3_BA1]
# set_property PACKAGE_PIN M1 [get_ports DDR3_BA2]

# set_property PACKAGE_PIN N3 [get_ports DDR3_nCAS]
# set_property PACKAGE_PIN M3 [get_ports DDR3_nRAS]
# set_property PACKAGE_PIN L6 [get_ports DDR3_nWE]
# set_property PACKAGE_PIN N4 [get_ports DDR3_CKE]
# set_property PACKAGE_PIN L3 [get_ports DDR3_ODT]
# set_property PACKAGE_PIN F4 [get_ports DDR3_nRST]

# set_property PACKAGE_PIN P5 [get_ports DDR3_CK_P]
# set_property PACKAGE_PIN P4 [get_ports DDR3_CK_N]

# set_property PACKAGE_PIN B2 [get_ports DDR3_D0]
# set_property PACKAGE_PIN F1 [get_ports DDR3_D1]
# set_property PACKAGE_PIN B1 [get_ports DDR3_D2]
# set_property PACKAGE_PIN D2 [get_ports DDR3_D3]
# set_property PACKAGE_PIN C2 [get_ports DDR3_D4]
# set_property PACKAGE_PIN F3 [get_ports DDR3_D5]
# set_property PACKAGE_PIN A1 [get_ports DDR3_D6]
# set_property PACKAGE_PIN G1 [get_ports DDR3_D7]
# set_property PACKAGE_PIN J5 [get_ports DDR3_D8]
# set_property PACKAGE_PIN G2 [get_ports DDR3_D9]
# set_property PACKAGE_PIN K1 [get_ports DDR3_D10]
# set_property PACKAGE_PIN G3 [get_ports DDR3_D11]
# set_property PACKAGE_PIN H2 [get_ports DDR3_D12]
# set_property PACKAGE_PIN H5 [get_ports DDR3_D13]
# set_property PACKAGE_PIN J1 [get_ports DDR3_D14]
# set_property PACKAGE_PIN H4 [get_ports DDR3_D15]

# set_property PACKAGE_PIN E2 [get_ports DDR3_DM0]
# set_property PACKAGE_PIN H3 [get_ports DDR3_DM1]

# set_property PACKAGE_PIN E1 [get_ports DDR3_DQS_P0]
# set_property PACKAGE_PIN D1 [get_ports DDR3_DQS_N0]
# set_property PACKAGE_PIN K2 [get_ports DDR3_DQS_P1]
# set_property PACKAGE_PIN J2 [get_ports DDR3_DQS_N1]

# set_property IOSTANDARD SSTL15 [get_ports {
#   DDR3_A0 DDR3_A1 DDR3_A2 DDR3_A3 DDR3_A4 DDR3_A5 DDR3_A6 DDR3_A7 DDR3_A8 DDR3_A9
#   DDR3_A10 DDR3_A11 DDR3_A12 DDR3_A13 DDR3_A14 DDR3_BA0 DDR3_BA1 DDR3_BA2
#   DDR3_nCAS DDR3_nRAS DDR3_nWE DDR3_CKE DDR3_ODT DDR3_nRST
#   DDR3_D0 DDR3_D1 DDR3_D2 DDR3_D3 DDR3_D4 DDR3_D5 DDR3_D6 DDR3_D7
#   DDR3_D8 DDR3_D9 DDR3_D10 DDR3_D11 DDR3_D12 DDR3_D13 DDR3_D14 DDR3_D15
#   DDR3_DM0 DDR3_DM1
# }]

# set_property IOSTANDARD DIFF_SSTL15 [get_ports {DDR3_CK_P DDR3_CK_N DDR3_DQS_P0 DDR3_DQS_N0 DDR3_DQS_P1 DDR3_DQS_N1}]

## Typical input termination for DDR3 byte lanes on Artix-7.
# set_property IN_TERM UNTUNED_SPLIT_40 [get_ports {
#   DDR3_D0 DDR3_D1 DDR3_D2 DDR3_D3 DDR3_D4 DDR3_D5 DDR3_D6 DDR3_D7
#   DDR3_D8 DDR3_D9 DDR3_D10 DDR3_D11 DDR3_D12 DDR3_D13 DDR3_D14 DDR3_D15
#   DDR3_DQS_P0 DDR3_DQS_N0 DDR3_DQS_P1 DDR3_DQS_N1
# }]

## -----------------------------------------------------------------------------
## GPIO header JP1 (GPIO1_*)
## Default VCCIO_A = 3.3V (can be changed by board rework per manual)
## -----------------------------------------------------------------------------
# set_property IOSTANDARD LVCMOS33 [get_ports { \
#   GPIO1_0P GPIO1_0N GPIO1_1P GPIO1_1N GPIO1_2P GPIO1_2N GPIO1_3P GPIO1_3N \
#   GPIO1_4P GPIO1_4N GPIO1_5P GPIO1_5N GPIO1_6P GPIO1_6N GPIO1_7P GPIO1_7N \
#   GPIO1_8P GPIO1_8N GPIO1_9P GPIO1_9N GPIO1_10P GPIO1_10N GPIO1_11P GPIO1_11N \
#   GPIO1_12P GPIO1_12N GPIO1_13P GPIO1_13N GPIO1_14P GPIO1_14N GPIO1_15P GPIO1_15N \
#   GPIO1_16P GPIO1_16N GPIO1_17P GPIO1_17N GPIO1_18P GPIO1_18N GPIO1_19P GPIO1_19N \
#   GPIO1_20P GPIO1_20N GPIO1_21P GPIO1_21N \
# }]

set_property -dict { PACKAGE_PIN F13 IOSTANDARD LVCMOS33 PULLUP true } [get_ports {gpio_i[0]}]; #GPIO1_0P
set_property -dict { PACKAGE_PIN F14 IOSTANDARD LVCMOS33 PULLUP true } [get_ports {gpio_i[1]}]; #GPIO1_0N
set_property -dict { PACKAGE_PIN E13 IOSTANDARD LVCMOS33 PULLUP true } [get_ports {gpio_i[2]}]; #GPIO1_1P
set_property -dict { PACKAGE_PIN E14 IOSTANDARD LVCMOS33 PULLUP true } [get_ports {gpio_i[3]}]; #GPIO1_1N
set_property -dict { PACKAGE_PIN D14 IOSTANDARD LVCMOS33 } [get_ports {gpio_o[0]}]; #GPIO1_2P
set_property -dict { PACKAGE_PIN D15 IOSTANDARD LVCMOS33 } [get_ports {gpio_o[1]}]; #GPIO1_2N
set_property -dict { PACKAGE_PIN E16 IOSTANDARD LVCMOS33 } [get_ports {gpio_o[2]}]; #GPIO1_3P
set_property -dict { PACKAGE_PIN D16 IOSTANDARD LVCMOS33 } [get_ports {gpio_o[3]}]; #GPIO1_3N
# set_property PACKAGE_PIN D17 [get_ports GPIO1_4P]
# set_property PACKAGE_PIN C17 [get_ports GPIO1_4N]
# set_property PACKAGE_PIN C13 [get_ports GPIO1_5P]
# set_property PACKAGE_PIN B13 [get_ports GPIO1_5N]
# set_property PACKAGE_PIN A13 [get_ports GPIO1_6P]
# set_property PACKAGE_PIN A14 [get_ports GPIO1_6N]
# set_property PACKAGE_PIN C14 [get_ports GPIO1_7P]
# set_property PACKAGE_PIN C15 [get_ports GPIO1_7N]
# set_property PACKAGE_PIN A15 [get_ports GPIO1_8P]
# set_property PACKAGE_PIN A16 [get_ports GPIO1_8N]
# set_property PACKAGE_PIN B15 [get_ports GPIO1_9P]
# set_property PACKAGE_PIN B16 [get_ports GPIO1_9N]
# set_property PACKAGE_PIN F16 [get_ports GPIO1_10P]
# set_property PACKAGE_PIN E17 [get_ports GPIO1_10N]
# set_property PACKAGE_PIN A18 [get_ports GPIO1_11P]
# set_property PACKAGE_PIN A19 [get_ports GPIO1_11N]
# set_property PACKAGE_PIN B17 [get_ports GPIO1_12P]
# set_property PACKAGE_PIN B18 [get_ports GPIO1_12N]
# set_property PACKAGE_PIN B20 [get_ports GPIO1_13P]
# set_property PACKAGE_PIN A20 [get_ports GPIO1_13N]
# set_property PACKAGE_PIN F19 [get_ports GPIO1_14P]
# set_property PACKAGE_PIN F20 [get_ports GPIO1_14N]
# set_property PACKAGE_PIN E19 [get_ports GPIO1_15P]
# set_property PACKAGE_PIN D19 [get_ports GPIO1_15N]
# set_property PACKAGE_PIN C18 [get_ports GPIO1_16P]
# set_property PACKAGE_PIN C19 [get_ports GPIO1_16N]
# set_property PACKAGE_PIN F18 [get_ports GPIO1_17P]
# set_property PACKAGE_PIN E18 [get_ports GPIO1_17N]
# set_property PACKAGE_PIN D20 [get_ports GPIO1_18P]
# set_property PACKAGE_PIN C20 [get_ports GPIO1_18N]
# set_property PACKAGE_PIN B21 [get_ports GPIO1_19P]
# set_property PACKAGE_PIN A21 [get_ports GPIO1_19N]
# set_property PACKAGE_PIN D21 [get_ports GPIO1_20P]
# set_property PACKAGE_PIN G21 [get_ports GPIO1_20N]
# set_property PACKAGE_PIN C22 [get_ports GPIO1_21P]
# set_property PACKAGE_PIN B22 [get_ports GPIO1_21N]

## -----------------------------------------------------------------------------
## GPIO header JP2 (GPIO2_*)
## -----------------------------------------------------------------------------
# set_property IOSTANDARD LVCMOS33 [get_ports { \
#   GPIO2_0P GPIO2_0N GPIO2_1P GPIO2_1N GPIO2_2P GPIO2_2N GPIO2_3P GPIO2_3N \
#   GPIO2_4P GPIO2_4N GPIO2_5P GPIO2_5N GPIO2_6P GPIO2_6N GPIO2_7P GPIO2_7N \
#   GPIO2_8P GPIO2_8N GPIO2_9P GPIO2_9N GPIO2_10P GPIO2_10N GPIO2_11P GPIO2_11N \
#   GPIO2_12P GPIO2_12N GPIO2_13P GPIO2_13N GPIO2_14P GPIO2_14N GPIO2_15P GPIO2_15N \
#   GPIO2_16P GPIO2_16N GPIO2_17P GPIO2_17N GPIO2_18P GPIO2_18N GPIO2_19P GPIO2_19N \
#   GPIO2_20P GPIO2_20N GPIO2_21P GPIO2_21N \
# }]

# set_property PACKAGE_PIN W21  [get_ports GPIO2_0P]
# set_property PACKAGE_PIN W22  [get_ports GPIO2_0N]
# set_property PACKAGE_PIN N17  [get_ports GPIO2_1P]
# set_property PACKAGE_PIN P17  [get_ports GPIO2_1N]
# set_property PACKAGE_PIN P19  [get_ports GPIO2_2P]
# set_property PACKAGE_PIN R19  [get_ports GPIO2_2N]
# set_property PACKAGE_PIN R18  [get_ports GPIO2_3P]
# set_property PACKAGE_PIN T18  [get_ports GPIO2_3N]
# set_property PACKAGE_PIN T21  [get_ports GPIO2_4P]
# set_property PACKAGE_PIN U21  [get_ports GPIO2_4N]
# set_property PACKAGE_PIN U22  [get_ports GPIO2_5P]
# set_property PACKAGE_PIN V22  [get_ports GPIO2_5N]
# set_property PACKAGE_PIN Y21  [get_ports GPIO2_6P]
# set_property PACKAGE_PIN Y22  [get_ports GPIO2_6N]
# set_property PACKAGE_PIN AA20 [get_ports GPIO2_7P]
# set_property PACKAGE_PIN AA21 [get_ports GPIO2_7N]
# set_property PACKAGE_PIN AB21 [get_ports GPIO2_8P]
# set_property PACKAGE_PIN AB22 [get_ports GPIO2_8N]
# set_property PACKAGE_PIN AA19 [get_ports GPIO2_9P]
# set_property PACKAGE_PIN AB20 [get_ports GPIO2_9N]
# set_property PACKAGE_PIN U20  [get_ports GPIO2_10P]
# set_property PACKAGE_PIN V20  [get_ports GPIO2_10N]
# set_property PACKAGE_PIN Y18  [get_ports GPIO2_11P]
# set_property PACKAGE_PIN Y19  [get_ports GPIO2_11N]
# set_property PACKAGE_PIN W19  [get_ports GPIO2_12P]
# set_property PACKAGE_PIN W20  [get_ports GPIO2_12N]
# set_property PACKAGE_PIN AA18 [get_ports GPIO2_13P]
# set_property PACKAGE_PIN AB18 [get_ports GPIO2_13N]
# set_property PACKAGE_PIN V18  [get_ports GPIO2_14P]
# set_property PACKAGE_PIN V19  [get_ports GPIO2_14N]
# set_property PACKAGE_PIN V17  [get_ports GPIO2_15P]
# set_property PACKAGE_PIN W17  [get_ports GPIO2_15N]
# set_property PACKAGE_PIN U17  [get_ports GPIO2_16P]
# set_property PACKAGE_PIN U18  [get_ports GPIO2_16N]
# set_property PACKAGE_PIN P14  [get_ports GPIO2_17P]
# set_property PACKAGE_PIN R14  [get_ports GPIO2_17N]
# set_property PACKAGE_PIN P16  [get_ports GPIO2_18P]
# set_property PACKAGE_PIN R17  [get_ports GPIO2_18N]
# set_property PACKAGE_PIN N13  [get_ports GPIO2_19P]
# set_property PACKAGE_PIN N14  [get_ports GPIO2_19N]
# set_property PACKAGE_PIN P15  [get_ports GPIO2_20P]
# set_property PACKAGE_PIN R16  [get_ports GPIO2_20N]
# set_property PACKAGE_PIN AB7  [get_ports GPIO2_21P]
# set_property PACKAGE_PIN AB6  [get_ports GPIO2_21N]

## -----------------------------------------------------------------------------
## Ethernet PHY (RTL8211E) - RGMII + MDIO
## -----------------------------------------------------------------------------
# set_property PACKAGE_PIN L16 [get_ports ETH_TXD0]
# set_property PACKAGE_PIN L14 [get_ports ETH_TXD1]
# set_property PACKAGE_PIN M13 [get_ports ETH_TXD2]
# set_property PACKAGE_PIN K14 [get_ports ETH_TXD3]
# set_property PACKAGE_PIN L13 [get_ports ETH_TXCK]
# set_property PACKAGE_PIN N19 [get_ports ETH_TXCTL]

# set_property PACKAGE_PIN J17 [get_ports ETH_RXD0]
# set_property PACKAGE_PIN K16 [get_ports ETH_RXD1]
# set_property PACKAGE_PIN L15 [get_ports ETH_RXD2]
# set_property PACKAGE_PIN M15 [get_ports ETH_RXD3]
# set_property PACKAGE_PIN H19 [get_ports ETH_RXCK]
# set_property PACKAGE_PIN K18 [get_ports ETH_RXCTL]

# set_property PACKAGE_PIN N22 [get_ports ETH_MDC]
# set_property PACKAGE_PIN N20 [get_ports ETH_MDIO]
# set_property PACKAGE_PIN L20 [get_ports ETH_nRST]

# set_property IOSTANDARD LVCMOS33 [get_ports {
#   ETH_TXD0 ETH_TXD1 ETH_TXD2 ETH_TXD3 ETH_TXCK ETH_TXCTL
#   ETH_RXD0 ETH_RXD1 ETH_RXD2 ETH_RXD3 ETH_RXCK ETH_RXCTL
#   ETH_MDC ETH_MDIO ETH_nRST
# }]

## Typical RGMII drive settings on Artix-7 side.
# set_property SLEW FAST [get_ports {ETH_TXD0 ETH_TXD1 ETH_TXD2 ETH_TXD3 ETH_TXCK ETH_TXCTL ETH_MDC}]
# set_property DRIVE 12 [get_ports {ETH_TXD0 ETH_TXD1 ETH_TXD2 ETH_TXD3 ETH_TXCK ETH_TXCTL ETH_MDC ETH_nRST}]
# set_property PULLUP true [get_ports ETH_MDIO]
