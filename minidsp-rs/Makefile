## MIT LICENSE


include $(TOPDIR)/rules.mk

PKG_NAME:=minidsp-rs
PKG_VERSION:=0.1.12
PKG_RELEASE:=6

PKG_BUILD_DIR:=$(BUILD_DIR)/minidsp-rs-$(PKG_VERSION)-$(PKG_RELEASE)
PKG_SOURCE:=minidsp-rs-$(PKG_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/mrene/minidsp-rs/tar.gz/v$(PKG_VERSION)?
PKG_HASH:=2ab458800db532e3e3d28255ff58e6a6f3a985778970bc07ca172611b775dd18

PKG_MAINTAINER:=sirjaymz@gmail.com
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE
PKG_URL:=https://github.com/sirjaymz/openwrt/minidsp-rs
PKG_BUILD_DEPENDS:=rust/host
## PKG_BUILD_PARALLEL:=1

define Package/minidsp-rs
  SECTION:=sound
  CATEGORY:=Sound
  TITLE:=alternative control software for certain MiniDSP products.
  DEPENDS:=$(RUST_ARCH_DEPENDS)
  URL:=https://github.com/sirjaymz/openwrt/minidsp-rs
endef

define Package/minidsp-rs/description
  minidsp-rs is from mrene on github, used to control Minidsp.com devices. \
  minidsp-rs is an alternative control software for certain MiniDSP products. \
  It exposes most (if not all) of the available configuration parameters in a \
  command line package, with an optional HTTP API in order to integrate with \
  custom DIY audio projects.
endef


## $(1) represents the package's temporary installation root.
## $(INSTALL_BIN) installs executable files.
## $(INSTALL_DATA) installs configuration and other non-executable files.
## $(INSTALL_DIR) creates destination directorie

## Define where the package files need to go...  This is not ready...
#define Package/minidsp-rs/install
#	$(INSTALL_DIR) $(1)/usr/bin
#	$(INSTALL_BIN) ./files/minidspd $(1)/usr/bin/minidspd
#
#	$(INSTALL_DIR) $(1)/etc/init.d
#	$(INSTALL_BIN) ./files/minidspd.init $(1)/etc/init.d/minidspd
#
#	$(INSTALL_DIR) $(1)/etc/minidsp
#	$(INSTALL_DATA) ./files/minidspd.config $(1)/etc/minidsp/config
#
#	$(INSTALL_DIR) $(1)/etc/minidsp/presets
#	$(INSTALL_DATA) ./files/minidsp/presets/default.json $(1)/etc/minidsp/presets/default.json
#endef


include $(INCLUDE_DIR)/package.mk
include $(INCLUDE_DIR)/host-build.mk
## include $(TOPDIR)/feeds/packages/lang/rust/rust-package.mk
include $(TOPDIR)/feeds/packages/lang/rust/rust-values.mk

define Build/Compile
  $(call Build/Compile/Cargo,,)
endef


CARGO_HOME:= $(STAGING_DIR_HOST)/.cargo
RUSTFLAGS="-C linker=$(TARGET_CC_NOCACHE) -C ar=$(TARGET_AR)"
CONFIGURE_VARS += CARGO_HOME=$(CARGO_HOME) RUSTFLAGS=$(RUSTFLAGS)


##  define Build/Compile
##   cd $(PKG_BUILD_DIR) && \
##   $(CONFIGURE_VARS) cargo build --release --target=$(REAL_GNU_TARGET_NAME)
## endef


## Below is from mrene/minidsp-rs build instructions. need to mod above couple of lines to integrate
## "cargo build --release --bin minidsp"
## # The binary will then available as target/release/minidsp




## define Package/minidsp-rs/conffiles
## /etc/minidsp/config.toml
## endef

## define Package/minidsp-rs/install
## 	$(INSTALL_DIR) $(1)/usr/bin
##  	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/bin/procs $(1)/usr/bin/
##  	$(INSTALL_DIR) $(1)/etc/minidsp
##  	$(INSTALL_CONF) ./files/etc/minidsp/config.toml $(1)/etc/minidsp/
## endef

## ifneq ($(CONFIG_USE_MUSL),)
##  TARGET_CFLAGS += -D_LARGEFILE64_SOURCE
## endif

$(eval $(call RustBinPackage,minidsp-rs))
$(eval $(call BuildPackage,minidsp-rs))