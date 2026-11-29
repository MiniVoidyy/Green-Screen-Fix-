#!/system/bin/sh
# Green Screen Fix - core worker (ultra fast, zero delay)
# Usage: apply.sh [--force]
MODDIR=${0%/*}
CONF_DIR=/data/adb/greenfix
CONF=$CONF_DIR/config
LOG=$CONF_DIR/log
STATUS=$CONF_DIR/status
FORCE=0
[ "$1" = "--force" ] && FORCE=1
log() {
  echo "$(date '+%m-%d %H:%M:%S') $1" >> "$LOG"
}
set_status() { echo "$1" > "$STATUS"; }
ENABLED=1
VALUE=1
NODE=auto
[ -f "$CONF" ] && . "$CONF"
mkdir -p "$CONF_DIR"
resolve_node() {
  [ "$NODE" != "auto" ] && [ -e "$NODE" ] && { TARGET="$NODE"; return 0; }
  for candidate in \
    /sys/devices/platform/panel_drv*/backlight/panel/device/lcd/panel/fix_green_screen \
    /sys/devices/platform/*/backlight/panel/device/lcd/panel/fix_green_screen \
    /sys/devices/soc/*/backlight/panel/device/lcd/panel/fix_green_screen \
    /sys/devices/virtual/graphics/fb0/fix_green_screen \
    /sys/class/graphics/fb0/fix_green_screen \
    /sys/devices/platform/msm_fb*/fix_green_screen \
    /sys/devices/platform/exynos-fb.*/fix_green_screen; do
    [ -e "$candidate" ] && { TARGET="$candidate"; return 0; }
  done
  return 1
}
TARGET=""
i=0
while [ "$i" -lt 2000 ]; do
  resolve_node && break
  i=$((i + 1))
done
if [ -z "$TARGET" ]; then
  waited=0
  while [ "$waited" -lt 2000 ]; do
    resolve_node && break
    slept=0
    while [ "$slept" -lt 500 ]; do
      resolve_node && break 2
      slept=$((slept + 1))
    done
    waited=$((waited + 1))
  done
fi
apply_fix() {
  echo "$VALUE" > "$TARGET" 2>/dev/null || return 1
  chmod 664 "$TARGET" 2>/dev/null
  chown system system "$TARGET" 2>/dev/null
  return 0
}
[ "$ENABLED" != "1" ] && [ "$FORCE" != "1" ] && { set_status "disabled"; exit 0; }
if [ -n "$TARGET" ]; then
  if apply_fix; then
    set_status "applied target=$TARGET"
    log "OK: wrote $VALUE to $TARGET (forced=$FORCE)"
  else
    set_status "write_failed"
    log "ERROR: could not write to $TARGET"
    exit 1
  fi
else
  set_status "node_not_found"
  log "ERROR: fix_green_screen node not found (unsupported device?)"
  exit 1
fi