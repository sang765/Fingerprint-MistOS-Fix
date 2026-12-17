#!/system/bin/sh
# Remove the fallback keylayout copies installed by post-fs-data.sh.

MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.

SRC="$MODDIR/system/usr/keylayout"
DST="/data/system/devices/keylayout"

for f in fp-keys.kl uinput-silead.kl uinput-goodix.kl uinput-fpc.kl; do
    [ -f "$SRC/$f" ] || continue
    if cmp -s "$SRC/$f" "$DST/$f" 2>/dev/null; then
        rm -f "$DST/$f"
    fi
done

exit 0
