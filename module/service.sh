#!/system/bin/sh
# Green Screen Fix - late_start service stage
# Safety net: if the panel driver re-registered after our early apply
# (or the early write raced), verify and reapply once. Cheap and idempotent.
MODDIR=${0%/*}
CONF_DIR=/data/adb/greenfix

[ -f "$CONF_DIR/config" ] || exit 0
ENABLED=1
. "$CONF_DIR/config" 2>/dev/null

if [ "$ENABLED" != "1" ]; then
  exit 0
fi

TARGET=""
for candidate in \
  /sys/devices/platform/panel_drv*/backlight/panel/device/lcd/panel/fix_green_screen \
  /sys/devices/platform/*/backlight/panel/device/lcd/panel/fix_green_screen; do
  if [ -e "$candidate" ]; then
    TARGET="$candidate"
    break
  fi
done

[ -n "$TARGET" ] || exit 0

CUR=$(cat "$TARGET" 2>/dev/null)
if [ "$CUR" != "1" ]; then
  echo 1 > "$TARGET" 2>/dev/null && \
    echo "$(date '+%m-%d %H:%M:%S') reapplied at service stage" >> "$CONF_DIR/log"
fi

echo "applied target=$TARGET" > "$CONF_DIR/status"
