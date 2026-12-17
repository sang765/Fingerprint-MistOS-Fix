#!/system/bin/sh
# Manually re-apply the fingerprint keylayout from KernelSU Manager.
#
# NOTE: InputReader reads a device's keylayout when the input device is
# configured (at boot). Re-copying the file does NOT live-reload it, so you
# still need to reboot after running this action.

MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.

SRC="$MODDIR/system/usr/keylayout"
DST="/data/system/devices/keylayout"

[ -d "$SRC" ] || { echo "Missing $SRC"; exit 1; }
mkdir -p "$DST" 2>/dev/null || exit 1
chmod 0755 "$DST" 2>/dev/null
chown 0:1000 "$DST" 2>/dev/null

for f in fp-keys.kl uinput-silead.kl uinput-goodix.kl uinput-fpc.kl; do
    [ -f "$SRC/$f" ] || continue
    cp -f "$SRC/$f" "$DST/$f" 2>/dev/null || continue
    chmod 0644 "$DST/$f" 2>/dev/null
    chown 0:1000 "$DST/$f" 2>/dev/null
    chcon u:object_r:system_data_file:s0 "$DST/$f" 2>/dev/null
    echo "Applied: $DST/$f"
done

echo "Done. Reboot to let Android reload the keylayout."
exit 0
