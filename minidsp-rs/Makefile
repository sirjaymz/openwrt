##
## OpenWrt package for minidsp-rs, built with the HOST's rustup toolchain
## (not feeds/packages/lang/rust) and linked by the OpenWrt cross toolchain.
## The Rust target triple follows the arch selected in menuconfig.
##
## One-time host setup:
##   curl https://sh.rustup.rs -sSf | sh
## Build:
##   make package/minidsp-rs/{clean,compile} V=s
##
## miniDSP WI-DG (MediaTek MT7688AN, MIPS 24KEc little-endian):
##   Target "MediaTek Ralink MIPS", Subtarget "MT76x8" -> mipsel_24kc

include $(TOPDIR)/rules.mk

PKG_NAME:=minidsp-rs
PKG_VERSION:=0.1.12
PKG_RELEASE:=10

# Tarball unpacks to minidsp-rs-$(PKG_VERSION), which is the default
# PKG_BUILD_DIR, so do NOT override PKG_BUILD_DIR.
PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION).tar.gz
PKG_SOURCE_URL:=https://codeload.github.com/mrene/minidsp-rs/tar.gz/v$(PKG_VERSION)?
PKG_HASH:=2ab458800db532e3e3d28255ff58e6a6f3a985778970bc07ca172611b775dd18

PKG_MAINTAINER:=sirjaymz@gmail.com
PKG_LICENSE:=Apache-2.0
PKG_LICENSE_FILES:=LICENSE

include $(INCLUDE_DIR)/package.mk

# ---------------------------------------------------------------------------
# Rust / rustup settings
# ---------------------------------------------------------------------------
RUST_TOOLCHAIN ?= stable
RUSTUP ?= $(shell command -v rustup 2>/dev/null || echo $(HOME)/.cargo/bin/rustup)
# "s" keeps the binaries small for flash; use 3 for speed
RUST_OPT_LEVEL ?= s

# ---------------------------------------------------------------------------
# OpenWrt arch -> Rust target triple
# (follows the mapping in feeds/packages/lang/rust/rust-values.mk)
# ---------------------------------------------------------------------------
RUST_ARM_ABI:=$(if $(CONFIG_SOFT_FLOAT),eabi,eabihf)
RUST_TARGET:=
RUST_ARCH_FLAGS:=
RUST_ARCH_CFLAGS:=

ifeq ($(ARCH),x86_64)
  RUST_TARGET:=x86_64-unknown-linux-musl
else ifeq ($(ARCH),i386)
  RUST_TARGET:=$(if $(filter pentium4,$(CPU_TYPE)),i686,i586)-unknown-linux-musl
else ifeq ($(ARCH),aarch64)
  RUST_TARGET:=aarch64-unknown-linux-musl
  RUST_ARCH_CFLAGS:=-mno-outline-atomics
else ifeq ($(ARCH),arm)
  ifeq ($(CONFIG_arm_v7),y)
    RUST_TARGET:=armv7-unknown-linux-musl$(RUST_ARM_ABI)
  else ifeq ($(CONFIG_arm_v6),y)
    RUST_TARGET:=arm-unknown-linux-musl$(RUST_ARM_ABI)
  else ifneq ($(CPU_TYPE),fa526)
    # ARMv5TE; ARMv4 (fa526) has no usable musl target
    RUST_TARGET:=armv5te-unknown-linux-musleabi
  endif
else ifneq ($(filter mips mipsel,$(ARCH)),)
  RUST_TARGET:=$(ARCH)-unknown-linux-musl
  # Rust defaults to MIPS32r2; step down for r1-only cores
  ifeq ($(CPU_TYPE),mips32)
    RUST_ARCH_FLAGS:=-C target-cpu=mips32 -C target-feature=-mips32r2
  endif
else ifeq ($(ARCH),mips64)
  RUST_TARGET:=mips64-openwrt-linux-musl
else ifeq ($(ARCH),mips64el)
  RUST_TARGET:=mips64el-unknown-linux-muslabi64
else ifeq ($(ARCH),riscv64)
  RUST_TARGET:=riscv64gc-unknown-linux-musl
else ifeq ($(ARCH),loongarch64)
  RUST_TARGET:=loongarch64-unknown-linux-musl
else ifeq ($(ARCH),powerpc64)
  RUST_TARGET:=powerpc64-unknown-linux-musl
else ifeq ($(ARCH),powerpc)
  RUST_TARGET:=powerpc-unknown-linux-musl
  RUST_ARCH_FLAGS:=$(if $(CONFIG_SOFT_FLOAT),-C target-feature=-hard-float)
endif

# Tier 3 targets ship no prebuilt std, so build it from rust-src.
# RUSTC_BOOTSTRAP lets a stable toolchain accept -Z build-std.
RUST_BUILD_STD:=$(if $(filter mips% powerpc-% powerpc64-%,$(RUST_TARGET)),1)
RUST_BUILD_STD_ARGS:=-Z build-std=std,panic_unwind

RUST_TARGET_US:=$(subst -,_,$(RUST_TARGET))
RUST_TARGET_UC:=$(shell echo $(RUST_TARGET_US) | tr a-z A-Z)

# Binaries to build/install (check the crate's [[bin]] names for your version)
MINIDSP_BINS:=minidsp minidspd

# Cargo registry/git cache lives in staging so it survives package cleans
MINIDSP_CARGO_HOME:=$(STAGING_DIR_HOST)/share/cargo-home

CARGO_ENV = \
	CARGO_HOME="$(MINIDSP_CARGO_HOME)" \
	CARGO_TARGET_DIR="$(PKG_BUILD_DIR)/target" \
	CARGO_PROFILE_RELEASE_OPT_LEVEL="$(RUST_OPT_LEVEL)" \
	$(if $(RUST_BUILD_STD),RUSTC_BOOTSTRAP=1) \
	CARGO_TARGET_$(RUST_TARGET_UC)_LINKER="$(TARGET_CC_NOCACHE)" \
	CC_$(RUST_TARGET_US)="$(TARGET_CC_NOCACHE)" \
	CXX_$(RUST_TARGET_US)="$(TARGET_CXX_NOCACHE)" \
	AR_$(RUST_TARGET_US)="$(TARGET_AR)" \
	CFLAGS_$(RUST_TARGET_US)="$(TARGET_CFLAGS) $(TARGET_CPPFLAGS) $(RUST_ARCH_CFLAGS)" \
	CXXFLAGS_$(RUST_TARGET_US)="$(TARGET_CXXFLAGS) $(TARGET_CPPFLAGS) $(RUST_ARCH_CFLAGS)" \
	PKG_CONFIG="$(STAGING_DIR_HOST)/bin/pkg-config" \
	PKG_CONFIG_ALLOW_CROSS=1 \
	PKG_CONFIG_PATH="$(STAGING_DIR)/usr/lib/pkgconfig" \
	PKG_CONFIG_LIBDIR="$(STAGING_DIR)/usr/lib/pkgconfig" \
	RUSTFLAGS="-C target-feature=-crt-static \
		-C link-self-contained=no \
		-C link-arg=-L$(STAGING_DIR)/usr/lib \
		-C link-arg=-Wl,-rpath-link=$(STAGING_DIR)/usr/lib \
		$(RUST_ARCH_FLAGS)"

# ---------------------------------------------------------------------------
# Package definition
# ---------------------------------------------------------------------------
define Package/minidsp-rs
  SECTION:=sound
  CATEGORY:=Sound
  TITLE:=Alternative control software for certain MiniDSP products
  URL:=https://github.com/mrene/minidsp-rs
  DEPENDS:=@(x86_64||i386||aarch64||arm||mips||mipsel||mips64||mips64el||riscv64||loongarch64||powerpc||powerpc64) +libusb-1.0 +libgcc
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
	$(if $(RUST_TARGET),,@echo "minidsp-rs: no Rust target for ARCH=$(ARCH) CPU_TYPE=$(CPU_TYPE)"; false)
	$(call Build/Prepare/Default)
	$(RUSTUP) toolchain install --profile minimal $(RUST_TOOLCHAIN)
	$(RUSTUP) $(if $(RUST_BUILD_STD),component add --toolchain $(RUST_TOOLCHAIN) rust-src,target add --toolchain $(RUST_TOOLCHAIN) $(RUST_TARGET))
endef

define Build/Configure
endef

define Build/Compile
	cd $(PKG_BUILD_DIR) && $(CARGO_ENV) \
		$(RUSTUP) run $(RUST_TOOLCHAIN) cargo build \
			--release --locked \
			--target $(RUST_TARGET) \
			$(if $(RUST_BUILD_STD),$(RUST_BUILD_STD_ARGS)) \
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
		$(INSTALL_CONF) ./files/config.toml $(1)/etc/minidsp/config.toml; \
		$(INSTALL_CONF) ./files/config.toml $(1)/etc/minidsp/config.toml.bak;)
endef

$(eval $(call BuildPackage,minidsp-rs))