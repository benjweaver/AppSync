# Changelog

Notable changes to this fork's package, `dev.benjweaver.appsyncunified`. Upstream's own history
is in `changelog-inline.html`.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.1.0] - 2026-12-24

### Changed

- The package accepts every iOS that a rootless jailbreak runs on: iOS 15 and above, with no
  upper limit. 1.0.0 declared 18.7 as the newest, and `dpkg` refused it on 18.7.1 and later.
  Only iOS 18.7 has been tested. The FrontBoard hook loads into SpringBoard,
  so on a version nobody has tried, build with `ASU_SKIP_FRONTBOARD=1` and try the installd
  hook alone first.
- The package provides `ai.akemi.appsyncunified` (as version 116.0) and
  `net.angelxwind.appsyncunified`, the names upstream's package answers to. Packages that
  depend on either, `appinst` among them, now install beside it, and it can take upstream's
  place while they are installed.

### Fixed

- A package that is not rootless builds again with current Theos: `asu_inject.c` set three
  paths with `ROOT_PATH()` at file scope. It was built for armv7, armv7s, arm64, and arm64e
  against the iPhoneOS 16.5 SDK (`TARGET=iphone:clang:16.5:7.0`) and not run. Only rootless
  packages are released.

### What was tested, and what was not

- **The code is 1.0.0's.** The two hooks and the install scripts in this version's `.deb` match
  1.0.0's instruction for instruction. Only the package's control data changed.
- **Tested, the control data**, with `dpkg` on a Mac against stand-in `firmware` packages: this
  version configures on iOS 15.0, on 18.7.2, and on later versions, is refused on 14.8, and
  takes the place of `ai.akemi.appsyncunified` while a package that depends on that name is
  installed.
- **Tested, the released file on a device**, later on the day it was released: an iPhone XS Max
  on iOS 18.7 (22H20), with Dopamine and ElleKit 1.2. With no AppSync installed, an app signed
  with `ldid` was refused. With this file installed, SpringBoard was restarted and stayed up;
  the app installed and started, with the FrontBoard hook's library among those loaded into it,
  and Settings opened. After the package was removed, an app signed the same way was refused,
  and SpringBoard was restarted again and stayed up. No crash or panic report came from any of
  it.
- **What that does not show.** As with 1.0.0, the test shows that the FrontBoard hook loads on
  iOS 18.7 and does no harm, not that it changes an outcome: an app signed with `ldid` also
  opened there with the installd hook alone.
- **Not tested:** any other iOS version, device, or jailbreak; a device without arm64e; a
  userspace reboot or a new jailbreak with the package installed.
- **Built, not run:** a package that is not rootless. **Not built:** `appinst`.

## [1.0.0] - 2026-12-19

The first version of this fork, based on AppSync Unified 116.0.

### Added

- Rootless packages build with current Xcode and Theos, for iOS 15 and above on arm64 and arm64e.
- `ASU_SKIP_FRONTBOARD=1` builds a package without the FrontBoard hook, the only part that loads
  into SpringBoard, so the installd hook can be tried alone on a new iOS version.

### Changed

- A rootless package never unloads `installd`'s LaunchDaemon. Unloading it and loading it again
  can leave a device without `installd` until the next boot if the load fails. The `postinst` and
  `prerm` now ask `installd` to exit, wait up to ten seconds, and say whether it did; launchd
  starts it again at the next install.
- A rootless package does not ship `asu_inject` or its LaunchDaemon, which upstream's `postinst`
  already removed on 64-bit devices. Nothing from the package runs at boot.
- The package has its own identifier, name, and maintainer, because upstream asks that modified
  builds not be passed around under `ai.akemi.appsyncunified`. It conflicts with and replaces that
  package: both install the same files.
- Declared support runs to iOS 18.7, from 18.2.

### Removed

- The warning printed when the package was not installed from upstream's repository.

### Fixed

- A debug build no longer fails on a header included inside an `extern "C"` block.
- The package scripts build with Theos's libroot-based `ROOT_PATH`.
- `dpkg` no longer warns about an obsolete `<` in the ElleKit conflict.

### Known issues

- Removing the package prints "AppSync Unified installation complete!". The install and
  removal scripts are one program upstream, and the line is not specific to installing.

### What was tested, and what was not

All of it on one device: an iPhone XS Max on iOS 18.7 (22H20), with Dopamine and ElleKit 1.2.

- **Tested, the installd hook alone**, in a package built with `ASU_SKIP_FRONTBOARD=1`. An app
  signed with `ldid` was refused without the package, installed and started with it, and was
  refused again after the package was removed.
- **Tested, the full package**, the same file as this release. SpringBoard was restarted with
  the FrontBoard hook installed and stayed up; an app signed with `ldid` installed and started,
  and Settings opened. After the package was removed and SpringBoard restarted again, an app
  signed the same way was refused. No crash or panic report came from any of it.
- **What that does not show.** On iOS 18.7 the system already answered "trusted" for both apps
  before the FrontBoard hook replaced the answer (read from a logging build), so the test shows
  that the hook loads there and does no harm, not that it changes an outcome. An app with an
  expired or revoked signature, the case the hook is for, was not tried.
- **Not tested:** any other iOS version, device, or jailbreak; a device without arm64e; a
  userspace reboot or a new jailbreak with the full package installed.
- **Not built:** the package that is not rootless, which needs armv7 and current Xcode cannot
  build, and `appinst`.

[Unreleased]: https://github.com/benjweaver/AppSync/compare/v1.1.0...benjweaver
[1.1.0]: https://github.com/benjweaver/AppSync/releases/tag/v1.1.0
[1.0.0]: https://github.com/benjweaver/AppSync/releases/tag/v1.0.0
