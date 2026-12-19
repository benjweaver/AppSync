ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
ARCHS = arm64
ASU_PKG_ACTIONS_CFLAGS = -DASU_ROOTLESS_PACKAGE
else
ARCHS = armv7 armv7s arm64
endif

include $(THEOS)/makefiles/common.mk

TOOL_NAME = postinst prerm

postinst_FILES = pkg-actions.m
postinst_CFLAGS += -fobjc-arc -fvisibility=hidden -DPOSTINST $(ASU_PKG_ACTIONS_CFLAGS)
postinst_FRAMEWORKS = CoreFoundation
postinst_INSTALL_PATH = /DEBIAN
postinst_CODESIGN_FLAGS = -S../entitlements.plist

prerm_FILES = pkg-actions.m
prerm_CFLAGS += -fobjc-arc -fvisibility=hidden $(ASU_PKG_ACTIONS_CFLAGS)
prerm_FRAMEWORKS = CoreFoundation
prerm_INSTALL_PATH = /DEBIAN
prerm_CODESIGN_FLAGS = -S../entitlements.plist

include $(THEOS_MAKE_PATH)/tool.mk
