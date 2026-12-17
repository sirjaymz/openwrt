include $(TOPDIR)/rules.mk

LUCI_TITLE:=LuCI editor for minidsp-rs config.toml
LUCI_DEPENDS:=+luci-base +minidsp-rs
LUCI_DESCRIPTION:=Simple text editor in Luci tied directly to minidsp's config.toml file
LUCI_PKGARCH:=all
LUCU_MAINTAINER:=sirjaymz@gmail.com

PKGARCH:=all
PKG_VERSION:=0.0.1
PKG_RELEASE:=4
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE
PKG_MAINTAINER:=sirjaymz@gmail.com

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature