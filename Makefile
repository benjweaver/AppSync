# A rootless package is for iOS 15 and above, which only runs on arm64 and arm64e devices.
ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
export TARGET = iphone:clang:latest:15.0
export ARCHS = arm64 arm64e
else
export TARGET = iphone:clang:latest:5.0
export ARCHS = armv7 armv7s arm64 arm64e
endif
export DEBUG = 0

THEOS_PACKAGE_DIR_NAME = debs
PACKAGE_VERSION = $(THEOS_PACKAGE_BASE_VERSION)

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += AppSyncUnified-installd
# ASU_SKIP_FRONTBOARD=1 leaves out the FrontBoard hook, which is the only part that loads into SpringBoard.
# Use it to try the installd hook alone on a new iOS version before anything can affect a respring or a boot.
ifneq ($(ASU_SKIP_FRONTBOARD),1)
SUBPROJECTS += AppSyncUnified-FrontBoard
endif
SUBPROJECTS += pkg-actions
# asu_inject and its LaunchDaemon are only used on 32-bit devices (the postinst removes the LaunchDaemon on 64-bit ones),
# so a rootless package does not ship them: nothing from this package then runs at boot.
ifneq ($(THEOS_PACKAGE_SCHEME),rootless)
SUBPROJECTS += asu_inject
endif

include $(THEOS_MAKE_PATH)/aggregate.mk

package::
ifndef THEOS_PACKAGE_SCHEME
	@$(_THEOS_PLATFORM_DPKG_DEB) -b -Zgzip "transitional/nodelete-net.angelxwind.appsyncunified" "$(THEOS_PACKAGE_DIR_NAME)/nodelete-net.angelxwind.appsyncunified.deb"
	@$(_THEOS_PLATFORM_DPKG_DEB) -b -Zgzip "transitional/nodelete-net.angelxwind.appsync70plus" "$(THEOS_PACKAGE_DIR_NAME)/nodelete-net.angelxwind.appsync70plus.deb"
	@$(_THEOS_PLATFORM_DPKG_DEB) -b -Zgzip "transitional/nodelete-net.angelxwind.appsync60plus" "$(THEOS_PACKAGE_DIR_NAME)/nodelete-net.angelxwind.appsync60plus.deb"
	@$(_THEOS_PLATFORM_DPKG_DEB) -b -Zgzip "transitional/nodelete-net.angelxwind.appsync50plus" "$(THEOS_PACKAGE_DIR_NAME)/nodelete-net.angelxwind.appsync50plus.deb"
endif

internal-stage::
ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
	$(ECHO_NOTHING)find "$(THEOS_STAGING_DIR)" -name "ai.akemi.asu_inject.plist" -delete$(ECHO_END)
	$(ECHO_NOTHING)find "$(THEOS_STAGING_DIR)" -type d -name "LaunchDaemons" -empty -delete$(ECHO_END)
endif

# The control file's "firmware (>= 5.0)" is for a package that is not rootless.
# Rootless jailbreaks start at iOS 15, so a rootless package declares that instead, and the build stops if it could not.
before-package::
ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
	$(ECHO_NOTHING)perl -pi -e 's/firmware \(>= 5\.0\)/firmware (>= 15.0)/' "$(THEOS_STAGING_DIR)/DEBIAN/control"$(ECHO_END)
	$(ECHO_NOTHING)grep -q "^Depends:.*firmware (>= 15\.0)" "$(THEOS_STAGING_DIR)/DEBIAN/control" || { echo "Makefile: the control file no longer has \"firmware (>= 5.0)\" to raise to 15.0 for a rootless package." >&2; exit 1; }$(ECHO_END)
endif

after-install::
	install.exec "killall backboardd; exit 0" # backboardd doesn't exist on iOS 5, but that's fine since… FrontBoard also doesn't exist on iOS 5. ;P
