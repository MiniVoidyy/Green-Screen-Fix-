#!/system/bin/sh
# Green Screen Fix - cleanup on uninstall
rm -rf /data/adb/greenfix

# best effort: restore stock value
for NODE in /sys/devices/platform/panel_drv*/backlight/panel/device/lcd/panel/fix_green_screen; do
  [ -e "$NODE" ] && echo 0 > "$NODE" 2>/dev/null
done
