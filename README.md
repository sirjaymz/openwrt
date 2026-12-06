# openwrt
These are Openwrt package compiliations of variuos apps.



Openwrt package of minidsp-rs from mrene, which allows after market control of minidsp devices via command line. This allows control of various minidsp and other devices via usb, etc.
Compiled to be embedded into Openwrt V25.12.6

Reference: https://github.com/mrene/minidsp-rs


ezbeq-esbc
Openwrt package of ezbeq from 3ll3d00d, which utilizes minidsp-rs to load BEQ bass profiles onto various DSP's, such as minidsp 2x4HD
esbc - added, as this deliniates the embedded single board computer Openwrt version
Compiled to be embedded into Openwrt V25.12.6

Reference:
ezbeq - https://github.com/3ll3d00d/ezbeq


luci-app-minidsp-rs
A simple front-end text editor written by claude for OpenWrt's LuCI web interface to allow end-users to edit the config.toml file needed by minidsp-rs.


luci-app-ezbeq-esbc
A simple front-end text editor written by claude for OpenWrt's LuCI web interface to allow end-users to edit the ezbeq.toml file needed by ezbeq.