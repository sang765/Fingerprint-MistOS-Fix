#!/system/bin/sh
# Fallback for KernelSU-Next setups without a metamodule that mounts
# /system. Android's InputReader also reads user keylayouts from
# /data/system/devices/keylayout before system_server starts.

MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.

SRC="$MODDIR/system/usr/keylayout"
DST="/data/system/devices/keylayout"

[ -d /data/system ] || exit 0
[ -d "$SRC" ] || exit 0

mkdir -p "$DST" 2>/dev/null || exit 0
chmod 0755 "$DST" 2>/dev/null
chown 0:1000 "$DST" 2>/dev/null
chcon u:object_r:system_data_file:s0 "$DST" 2>/dev/null

for f in fp-keys.kl uinput-silead.kl uinput-goodix.kl uinput-fpc.kl; do
    [ -f "$SRC/$f" ] || continue
    cp -f "$SRC/$f" "$DST/$f" 2>/dev/null || continue
    chmod 0644 "$DST/$f" 2>/dev/null
    chown 0:1000 "$DST/$f" 2>/dev/null
    chcon u:object_r:system_data_file:s0 "$DST/$f" 2>/dev/null
done

exit 0
