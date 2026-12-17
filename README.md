# Fingerprint Home Fix (fog / MistOS)

English | [Tiếng Việt](README_vi.md)

KernelSU-Next module for the Redmi 10C (codename `fog`) on MistOS, fixing the issue where accidentally touching the fingerprint sensor after the phone is unlocked returns to the home screen like pressing the Home button.

## Root cause

On the fog kernel `4.19` (greenforce/KSUN_SUSFS build), the Silead fingerprint driver (`drivers/input/fingerprint/silead/silead_fp.c`) registers an input device named `fp-keys` and reports `KEY_HOMEPAGE` (172) for click/double-click/long-press gestures:

```c
{ NAV_KEY_CLICK,     KEY_HOMEPAGE },
{ NAV_KEY_DCLICK,    KEY_HOMEPAGE },
{ NAV_KEY_LONGPRESS, KEY_HOMEPAGE },
```

MistOS ships keylayout files `uinput-fpc.kl`, `uinput-goodix.kl`, and `uinput-silead.kl` (all commented out) but is **missing `fp-keys.kl`**. Because no device-specific keylayout is found for `fp-keys`, Android InputReader falls back to `Generic.kl`, which maps `key 172 HOME`. As a result, key 172 from the fingerprint sensor becomes `KEYCODE_HOME`; once the phone is unlocked, an accidental touch on the sensor goes back to the launcher.

## What the module does

The module provides dedicated keylayouts for the fingerprint sensor, mapping the sensor's navigation key codes (`HOME`, `HOMEPAGE`, `MENU`, `BACK`, arrow keys, `CAMERA`) to `UNKNOWN`. Android receives `AKEYCODE_UNKNOWN` and ignores it, so no Home event is generated anymore.

**Fingerprint unlock is not affected**: fingerprint authentication goes through the biometric HAL/sensor, not through the `fp-keys` input device. Only the sensor's Home key emulation is disabled.

The keylayouts are placed in two locations to work with any KernelSU-Next configuration:

1. `system/usr/keylayout/*.kl` — mounted into `/system` by a metamodule (such as `meta-overlayfs`).
2. `post-fs-data.sh` copies them to `/data/system/devices/keylayout/` — Android InputReader also reads user keylayouts from there, used when no metamodule mounts `/system`.

## Requirements

- Redmi 10C (`fog`) running MistOS / a kernel whose Silead fingerprint driver registers the `fp-keys` input device (or `uinput-silead`).
- Rooted with KernelSU-Next.
- To use the `/system` mount approach, a metamodule such as `meta-overlayfs` is required.

## Installation

1. Build or download the zip file from Releases.
2. Open KernelSU-Next Manager → Modules → **+** button → select the zip file.
3. Reboot.
4. Unlock with the fingerprint sensor as usual, then touch the sensor while on the home screen — the phone no longer jumps back to Home.

## Build

```sh
./build.sh
```

The zip file is created in the repository root. Only the necessary files (`module.prop`, `customize.sh`, `post-fs-data.sh`, `uninstall.sh`, `system/`) are packaged.

## Uninstall

Remove the module in KernelSU-Next Manager and reboot. `uninstall.sh` removes the copies in `/data/system/devices/keylayout/`. If you only disable the module without removing it, the fallback copies remain until they are deleted; remove the module fully to restore the original behavior.

## Checking after installation

```sh
# Keylayout files were mounted / copied
cat /system/usr/keylayout/fp-keys.kl
cat /data/system/devices/keylayout/fp-keys.kl

# Check the keylayout in use for the fp-keys device
dumpsys input | grep -A3 -B3 "fp-keys"
```

In the `dumpsys input` output, the `fp-keys` device should show the `fp-keys.kl` keylayout (instead of `Generic.kl`).

## License

MIT
