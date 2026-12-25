include $(TOPDIR)/rules.mk

PKG_NAME:=ezbeq-esbc
PKG_VERSION:=2.13.5
PKG_RELEASE:=8
PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/3ll3d00d/ezbeq.git
PKG_SOURCE_VERSION:=415ec834649c80615a2fbd82bc43cb4bb90e3349
PKG_MIRROR_HASH:=a97ced05602e6ce5242264bc90662a073b6415864f01893f025d67c74cdb01c3
PYTHON3_PKG_BUILD_VARS:=SETUPTOOLS_SCM_PRETEND_VERSION=$(PKG_VERSION)
PYTHON3_PKG_WHEEL_NAME:=ezbeq

PKGARCH:=all
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE
PKG_MAINTAINER:=sirjaymz@gmail.com

include $(INCLUDE_DIR)/package.mk
include $(TOPDIR)/feeds/packages/lang/python/python3-package.mk

define Package/ezbeq-esbc
  SECTION:=sound
  CATEGORY:=Sound
  TITLE:=Bass EQ loader service for miniDSP and HT processors
  URL:=https://github.com/sirjaymz/openwrt/tree/main/ezbeq-esbc
  DEPENDS:= \
	+python3-light \
	+python3-asyncio \
	+python3-logging \
	+python3-openssl \
	+python3-sqlite3 \
	+python3-yaml \
	+python3-twisted \
	+python3-flask \
	+python3-requests \
	+python3-dateutil \
	+python3-psutil \
	+python3-brotli \
	+python3-jsonschema \
	+python3-jsonschema-specifications \
	+python3-referencing \
	+python3-rpds-py \
	+ca-bundle \
	+python3-attrs \
	+python3-hyperlink \
	+minidsp-rs
endef

define Package/ezbeq-esbc/description
  Web application and API for loading Bass EQ (BEQ) filters onto miniDSP devices.
endef

define Package/ezbeq-esbc/conffiles
	/.ezbeq/ezbeq.yml
endef

# Tell OpenWrt python3-package.mk not to fail on missing host-side pip dependencies
PYTHON3_PKG_SETUP_ARGS:=--no-deps

# Pure-Python packages not in OpenWrt feeds (pin jsonschema<4.18 to avoid Rust rpds-py)
PURE_PY_DEPS:= \
	"Flask-Compress==1.14" \
	"plumbum>=1.8.1,<3.0" \
	"autobahn>=24.4.2,<27.0" \
	"txaio>=23.1.1" \
	"semver>=3.0.0,<4.0" \
	"flask-restx>=1.3.0,<2.0" \
	"aniso8601>=9.0.0" \
	"prometheus-client>=0.17.1,<1.0" \
	"blinker>=1.6.2"

define Build/Compile
	# 1. Build the React web UI into ezbeq/ui
	( cd $(PKG_BUILD_DIR)/ui && yarn install --frozen-lockfile && yarn build )

	# 2. Download pure-Python (any-arch) wheels only; fails immediately if a C/Rust wheel slips in
	mkdir -p $(PKG_BUILD_DIR)/py-wheels
	python3 -m pip download \
		--dest $(PKG_BUILD_DIR)/py-wheels \
		--no-deps \
		--only-binary=:all: \
		--platform any \
		$(PURE_PY_DEPS)
		
	# 2.1 Per Claude.ai
	# Download ijson, removed from PURE_PY_DEPS as ijson only ships universal py3-none-any wheels up to 3.1.1.from 3.2 onward its wheels are
	# platform-specific (they bundle a compiled C backend), so --platform any --only-binary=:all: filters them all out. ezbeq needs 3.2.3 or newer, 
	# so you can't use the wheel route.
	# Fix: take ijson from its source tarball and use only its pure-Python code
	# ijson works without the C extension. It falls back to its python backend (or yajl2_cffi/yajl2_ctypes if available).
	# It's slower, but fine for ezbeq's BEQ catalogue parsing, and it keeps the package architecture-independent.
	
	python3 -m pip download \
		--dest $(PKG_BUILD_DIR)/py-sdist \
		--no-deps \
		--no-binary=ijson \
		"ijson>=3.2.3,<4.0"
	mkdir -p $(PKG_BUILD_DIR)/ijson-src
	tar -xzf $(PKG_BUILD_DIR)/py-sdist/ijson-*.tar.gz -C $(PKG_BUILD_DIR)/ijson-src
	
	# 3. Build ezbeq itself
	$(call Py3Build/Compile)
endef

define Py3Package/ezbeq-esbc/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(CP) $(PKG_INSTALL_DIR)/usr/bin/* $(1)/usr/bin/

	# Unpack pure-Python wheels directly into target site-packages
	$(INSTALL_DIR) $(1)$(PYTHON3_PKG_DIR)
	for whl in $(PKG_BUILD_DIR)/py-wheels/*.whl; do \
		python3 -m zipfile -e "$$$$whl" $(1)$(PYTHON3_PKG_DIR)/; \
	done
	$(CP) $$$$(find $(PKG_BUILD_DIR)/ijson-src -type d -name ijson -path '*/ijson-*' | head -n1) $(1)$(PYTHON3_PKG_DIR)/
	
	$(INSTALL_DIR) $(1)/.ezbeq
	$(INSTALL_CONF) ./files/.ezbeq/ezbeq.yml $(1)/.ezbeq/ezbeq.yml
	$(INSTALL_CONF) ./files/.ezbeq/ezbeq.yml $(1)/.ezbeq/ezbeq.yml.bak
	$(INSTALL_DATA) ./files/.ezbeq/ezbeq.example.wwr.yml $(1)/.ezbeq/ezbeq.example.wwr.yml
	$(INSTALL_DATA) ./files/.ezbeq/database.json $(1)/.ezbeq/database.json
	$(INSTALL_DATA) ./files/.ezbeq/ezbeq.db  $(1)/.ezbeq/ezbeq.db
	$(INSTALL_DATA) ./files/.ezbeq/version.txt  $(1)/.ezbeq/version.txt


	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/ezbeq.init $(1)/etc/init.d/ezbeq
endef

$(eval $(call Py3Package,ezbeq-esbc))
$(eval $(call BuildPackage,ezbeq-esbc))
