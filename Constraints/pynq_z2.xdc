## ============================================================================
## ARGUS - PYNQ-Z2
## FPGA-Based Edge AI / Ethernet Alert System
## Board      : PYNQ-Z2
## FPGA       : XC7Z020CLG400-1
## ============================================================================


## ============================================================================
## ARGUS STATUS LEDS
## ============================================================================

## Green LED - PYNQ-Z2 LED0
set_property -dict {PACKAGE_PIN R14 IOSTANDARD LVCMOS33} \
    [get_ports {green_led}]


## Red LED - PYNQ-Z2 LED2
set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} \
    [get_ports {red_led}]


## ============================================================================
## ARGUS ALERT OUTPUT
## ============================================================================

## Alert pulse output - PMOD A
## PYNQ-Z2 PMOD A signal
set_property -dict {PACKAGE_PIN Y16 IOSTANDARD LVCMOS33} \
    [get_ports {alert_pulse}]


## ============================================================================
## BITSTREAM CONFIGURATION
## ============================================================================

## Enable bitstream compression
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]

## Pull unused FPGA pins up
set_property BITSTREAM.CONFIG.UNUSEDPIN Pullup [current_design]


## ============================================================================
## END OF ARGUS XDC
## ============================================================================