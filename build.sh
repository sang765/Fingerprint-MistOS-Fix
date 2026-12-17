#!/bin/sh
# Build an installable KernelSU-Next module zip.
set -eu

VERSION=$(sed -n 's/^version=//p' module.prop | head -n 1)
OUT=${1:-"Fingerprint-MistOS-Fix-${VERSION}.zip"}

rm -f "$OUT"
zip -r "$OUT" \
    module.prop \
    customize.sh \
    action.sh \
    post-fs-data.sh \
    uninstall.sh \
    system \
    -x '*.DS_Store'

echo "Built: $OUT"
