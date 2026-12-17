# Changelog

## v1.0.1

- Verified on Redmi 10C (fog) / MistOS / KernelSU-Next: the active metamodule
  has `mount: false`, so the `system/` overlay is not mounted. The module now
  documents and relies on the `/data/system/devices/keylayout/` path, which is
  what actually makes it work on this device.
- Added `action.sh` so the keylayout can be re-applied from KernelSU Manager
  without reinstalling (a reboot is still needed to reload InputReader).
- Documented that KernelSU-Next stages modules in `modules_update` and the fix
  only takes effect after a reboot.

## v1.0.0

- Initial release for Redmi 10C (fog) on MistOS.
- Maps fingerprint sensor input keys (`fp-keys`, `uinput-silead`,
  `uinput-goodix`, `uinput-fpc`) to `UNKNOWN` so accidental touches no longer
  trigger HOME when the phone is unlocked.
- Uses a system overlay when a KernelSU-Next metamodule is available, with a
  `/data/system/devices/keylayout` fallback.
- Removes the fallback keylayout copies on uninstall.
