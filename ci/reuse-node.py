"""Reuse only the target install tree produced by this run's prepare job."""
from pathlib import Path

recipe = Path("feeds/packages/lang/node/Makefile")
text = recipe.read_text()
marker = "$(eval $(call BuildPackage,node))"
if text.count(marker) != 1 or "$(PKG_INSTALL_DIR)/usr/bin/node" not in text:
    raise SystemExit("Unexpected Node.js package layout; refusing to rebuild V8 in the firmware job")

# Keep upstream host tools, dependency checks, headers and package recipes.
# Only replace the target configure/compile/install steps with their saved output.
install = r"""define Build/Configure
endef
define Build/Compile
endef
define Build/Install
	$(INSTALL_DIR) $(PKG_INSTALL_DIR)
	tar --zstd -xf $(TOPDIR)/../node-install.tar.zst -C $(PKG_INSTALL_DIR)
	test -x $(PKG_INSTALL_DIR)/usr/bin/node
endef

"""
recipe.write_text(text.replace(marker, install + marker))
