#!/system/bin/sh

ui_print "- Fingerprint Home Fix (fog / MistOS)"
ui_print "- Disable fingerprint HOME key emulation, keep unlock"

# The system/ overlay works when a KernelSU-Next metamodule (for example
# meta-overlayfs) is installed.
set_perm_recursive "$MODPATH/system/usr/keylayout" 0 0 0755 0644

ui_print "- Reboot required"
