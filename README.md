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
A simple front-end text editor written by claude for OpenWrt's LuCI web interface to allow end-users to edit the ezbeq.yml file needed by ezbeq.




Setup

Since the miniDSP WI-DG only as 32mb flash and 128mb ddr2 memory, we are going to have to use a micro sdcard in the slot to give us more space for all the files.
8 GB is more than suitable. Any size for the most part is acceptable. 

I was able to remove allot of unused packages that were not used for our purposes, (iptables, firewall, dnsmasq, dhcpd, etc,), that were initially included in the official releases, and not needed, for our purposes. Since upgrading to Openwrt with Linux kermel 6.12.121, as this is intended to be installed on a local network, I thought we could use as much space as possbile to fit ezbeq, and all it's python3 dependencies, as well as minidsp-rs, and it's limited dependencies. But, no matter what I tried, I was still 2mb over the limit. 

So to expand the file storage space, installed Openwrt's /overlay solution onto the micro sdcard, creating plenty of space for packages. The gotcha is, not I have to have addtional methods to provide all the necessary .apk files to get it up and runnign, but also, boot time support for mmc, sdhci, storage, etc. to allow the kernel to see it from the get go. 

Luci is installed on port 80 still, in a limied setup for administration of the device.  this allows full control of the ip address on ethernet interface or setup the wireless card, ability to edit the exbeq config and minidsp-rs config files as well. 

As normal, ezbeq is installed on it's default port 8080, with all it's dependencies. logging is turned on as well, since there is allot more space. 

The initial firmware install is just the basics.
Automated scripts are ran to get everything downloaded and installed via the apk manager.

I've created a troubleshooting file as well, in case there's issues.