# Changelog

## v1.0.0

- Initial release for Redmi 10C (fog) on MistOS.
- Maps fingerprint sensor input keys (`fp-keys`, `uinput-silead`,
  `uinput-goodix`, `uinput-fpc`) to `UNKNOWN` so accidental touches no longer
  trigger HOME when the phone is unlocked.
- Uses a system overlay when a KernelSU-Next metamodule is available, with a
  `/data/system/devices/keylayout` fallback.
- Removes the fallback keylayout copies on uninstall.
