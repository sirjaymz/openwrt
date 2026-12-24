minidsp-rs changelog on Openwrt

PKG_10
Dec.18.2026

Renamed config.example.wildwoodredeux.toml to config.example.wwr.toml for brevity
fixed minidspd.init to remove broken service stop and service restart. procd handles normally. 


PKG_9
Dec.17.2026

Fixed - Created /files/minidspd.init to setup minidspd service correctly. Makefile made the call, init file didn't exist.


PKG_8
Dec.15.2026

New - Created dev branch in github to test development builds.
New - Created Makefile.changelog.md
Fixed - Updated PKG license from MIT to Apache 2.0 to follow the upstream minidsp-rs official release from mrene

Most items changed with claude.ai assistance/reviewed
Added ARCH selection based on Openwrt's triple target.
    Using a Virtualbox for testing, previous versions were getting specific to x86_64, which is only a test platform to ensure things work, editable, start during boot, etc. However, it became apparent it was getting to specific for the test platform and losing sight of the cross-compiling aspect needed for Openwrt. 
    Added the ifeq sections to allow for multi-target, though, initial target is the miniDSP WI-DG, mipsel_24kc_musl for the MediaTek 7688.

Fixed - removed PKGARCH:=all - this conflicted with selection of architecture selected.
Added Openwrt .config file for user to compile exactly


PKG_7
Dec.14.2026

Added PKGARCH:=all in efforts to get it to compile on multiple architectures. 


PKG_6
Dec.14.2026

Updated PKG_MAINTAINER

Dec.2025-ish

PKG_1_to_5
Experimental Only