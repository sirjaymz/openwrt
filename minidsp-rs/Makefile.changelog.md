Dec.15.2026
PKG_8

Created Makefile.changelog.md
Updated PKG license from MIT to Apache 2.0 to follow the upstream minidsp-rs official release from mrene

Most items changed with claude.ai assistance/reviewed
Added ARCH selection based on Openwrt's triple target.
    Using a Virtualbox for testing, previous versions were getting specific to x86_64, which is only a test platform to ensure things work, editable, start during boot, etc. However, it became apparent it was getting to specific for the test platform and losing sight of the cross-compiling aspect needed for Openwrt. 

removed PKGARCH:=all - this conflicted with selection of architecture selected.


Added Openwrt .config file for user to compile exactly


PKG_7
Dec.14.2026

Added PKGARCH:=all in efforts to get it to compile on multiple architectures. 


PKG_6
Dec.14.2026

Updated PKG_MAINTAINER

