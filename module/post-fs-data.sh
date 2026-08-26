#!/system/bin/sh
# Green Screen Fix - post-fs-data stage (earliest boot hook)
# We do NOT wait here: blocking post-fs-data slows down every boot.
# Instead we spawn the worker in the background; it applies the fix
# within milliseconds of the panel driver registering its sysfs node.
MODDIR=${0%/*}

[ -d /data/adb/greenfix ] || mkdir -p /data/adb/greenfix

sh "$MODDIR/apply.sh" --boot >/dev/null 2>&1 &
