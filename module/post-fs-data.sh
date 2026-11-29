#!/system/bin/sh
# Green Screen Fix - post-fs-data stage (earliest boot hook)
MODDIR=${0%/*}
[ -d /data/adb/greenfix ] || mkdir -p /data/adb/greenfix
sh "$MODDIR/apply.sh" --boot >/dev/null 2>&1 &
