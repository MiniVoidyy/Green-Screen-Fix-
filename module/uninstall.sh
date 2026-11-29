#!/system/bin/sh
# Green Screen Fix - cleanup on uninstall
rm -rf /data/adb/greenfix
for NODE in /sys/devices/platform/panel_drv*/backlight/panel/device/lcd/panel/fix_green_screen \
            /sys/devices/platform/*/backlight/panel/device/lcd/panel/fix_green_screen \
            /sys/devices/soc/*/backlight/panel/device/lcd/panel/fix_green_screen \
            /sys/devices/virtual/graphics/fb0/fix_green_screen \
            /sys/class/graphics/fb0/fix_green_screen; do
  [ -e "$NODE" ] && echo 0 > "$NODE" 2>/dev/null
done