#!/system/bin/sh
# Green Screen Fix - late_start service stage (safety net)
MODDIR=${0%/*}
CONF_DIR=/data/adb/greenfix
[ -f "$CONF_DIR/config" ] || exit 0
ENABLED=1
. "$CONF_DIR/config" 2>/dev/null
[ "$ENABLED" != "1" ] && exit 0
TARGET=""
for candidate in \
  /sys/devices/platform/panel_drv*/backlight/panel/device/lcd/panel/fix_green_screen \
  /sys/devices/platform/*/backlight/panel/device/lcd/panel/fix_green_screen \
  /sys/devices/soc/*/backlight/panel/device/lcd/panel/fix_green_screen \
  /sys/devices/virtual/graphics/fb0/fix_green_screen \
  /sys/class/graphics/fb0/fix_green_screen \
  /sys/devices/platform/msm_fb*/fix_green_screen \
  /sys/devices/platform/exynos-fb.*/fix_green_screen; do
  [ -e "$candidate" ] && { TARGET="$candidate"; break; }
done
[ -n "$TARGET" ] || exit 0
CUR=$(cat "$TARGET" 2>/dev/null)
[ "$CUR" != "1" ] && echo 1 > "$TARGET" 2>/dev/null && \
  echo "$(date '+%m-%d %H:%M:%S') reapplied at service stage" >> "$CONF_DIR/log"
echo "applied target=$TARGET" > "$CONF_DIR/status"