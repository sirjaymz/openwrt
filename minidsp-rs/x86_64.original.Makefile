## MIT LICENSE - Incorrectly licensed pkg. 
##
## OpenWrt package for minidsp-rs, built with the HOST's rustup toolchain
## (not feeds/packages/lang/rust) and linked by the OpenWrt cross toolchain.
##
## One-time host setup:
##   curl https://sh.rustup.rs -sSf | sh
## Build:
##   make package/minidsp-rs/{clean,compile} V=s

include $(TOPDIR)/rules.mk

PKG_NAME:=minidsp-rs
PKG_VERSION:=0.1.12
PKG_RELEASE:=7
PKGARCH:=all

# Tarball unpacks to minidsp-rs-$(PKG_VERSION), which is the default
# PKG_BUILD_DIR, so do NOT override PKG_BUILD_DIR.
PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/mrene/minidsp-rs/tar.gz/v$(PKG_VERSION)?
PKG_HASH:=2ab458800db532e3e3d28255ff58e6a6f3a985778970bc07ca172611b775dd18

PKG_MAINTAINER:=sirjaymz@gmail.com
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE

include $(INCLUDE_DIR)/package.mk

# ---------------------------------------------------------------------------
# Rust / rustup settings
# ---------------------------------------------------------------------------
RUST_TOOLCHAIN ?= stable
RUSTUP ?= $(shell command -v rustup 2>/dev/null || echo $(HOME)/.cargo/bin/rustup)

# Rust target triple matching OpenWrt x86_64 (musl libc)
RUST_TARGET:=x86_64-unknown-linux-musl
RUST_TARGET_US:=$(subst -,_,$(RUST_TARGET))
RUST_TARGET_UC:=$(shell echo $(RUST_TARGET_US) | tr a-z A-Z)

# Binaries to build/install (check the crate's [[bin]] names for your version)
MINIDSP_BINS:=minidsp minidspd

# Cargo registry/git cache lives in staging so it survives package cleans
MINIDSP_CARGO_HOME:=$(STAGING_DIR_HOST)/share/cargo-home

CARGO_ENV = \
	CARGO_HOME="$(MINIDSP_CARGO_HOME)" \
	CARGO_TARGET_DIR="$(PKG_BUILD_DIR)/target" \
	CARGO_TARGET_$(RUST_TARGET_UC)_LINKER="$(TARGET_CC_NOCACHE)" \
	CC_$(RUST_TARGET_US)="$(TARGET_CC_NOCACHE)" \
	CXX_$(RUST_TARGET_US)="$(TARGET_CXX_NOCACHE)" \
	AR_$(RUST_TARGET_US)="$(TARGET_AR)" \
	CFLAGS_$(RUST_TARGET_US)="$(TARGET_CFLAGS) $(TARGET_CPPFLAGS)" \
	CXXFLAGS_$(RUST_TARGET_US)="$(TARGET_CXXFLAGS) $(TARGET_CPPFLAGS)" \
	PKG_CONFIG="$(STAGING_DIR_HOST)/bin/pkg-config" \
	PKG_CONFIG_ALLOW_CROSS=1 \
	PKG_CONFIG_PATH="$(STAGING_DIR)/usr/lib/pkgconfig" \
	PKG_CONFIG_LIBDIR="$(STAGING_DIR)/usr/lib/pkgconfig" \
	RUSTFLAGS="-C target-feature=-crt-static \
		-C link-self-contained=no \
		-C link-arg=-L$(STAGING_DIR)/usr/lib \
		-C link-arg=-Wl,-rpath-link=$(STAGING_DIR)/usr/lib"

# ---------------------------------------------------------------------------
# Package definition
# ---------------------------------------------------------------------------
define Package/minidsp-rs
  SECTION:=sound
  CATEGORY:=Sound
  TITLE:=Alternative control software for certain MiniDSP products
  URL:=https://github.com/mrene/minidsp-rs
  DEPENDS:=@(x86_64) +libusb-1.0 +libgcc
endef

define Package/minidsp-rs/description
  minidsp-rs (by mrene) is an alternative control software for certain
  MiniDSP products. It exposes most of the available configuration
  parameters in a command line tool, with an optional HTTP API for
  integration with custom DIY audio projects.
endef

# ---------------------------------------------------------------------------
# Build steps
# ---------------------------------------------------------------------------
define Build/Prepare
	$(call Build/Prepare/Default)
	$(RUSTUP) toolchain install --profile minimal $(RUST_TOOLCHAIN)
	$(RUSTUP) target add --toolchain $(RUST_TOOLCHAIN) $(RUST_TARGET)
endef

define Build/Configure
endef

define Build/Compile
	cd $(PKG_BUILD_DIR) && $(CARGO_ENV) \
		$(RUSTUP) run $(RUST_TOOLCHAIN) cargo build \
			--release --locked \
			--target $(RUST_TARGET) \
			$(foreach b,$(MINIDSP_BINS),--bin $(b))
endef

# ---------------------------------------------------------------------------
# Install (OpenWrt strips binaries automatically when packaging)
# ---------------------------------------------------------------------------
define Package/minidsp-rs/conffiles
/etc/minidsp/config.toml
endef

define Package/minidsp-rs/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(foreach b,$(MINIDSP_BINS), \
		$(INSTALL_BIN) $(PKG_BUILD_DIR)/target/$(RUST_TARGET)/release/$(b) $(1)/usr/bin/;)
	$(if $(wildcard ./files/minidspd.init), \
		$(INSTALL_DIR) $(1)/etc/init.d; \
		$(INSTALL_BIN) ./files/minidspd.init $(1)/etc/init.d/minidspd;)
	$(if $(wildcard ./files/config.toml), \
		$(INSTALL_DIR) $(1)/etc/minidsp; \
		$(INSTALL_CONF) ./files/config.toml $(1)/etc/minidsp/config.toml;)
endef

$(eval $(call BuildPackage,minidsp-rs))