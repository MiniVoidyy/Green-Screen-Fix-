#!/system/bin/sh
###############################
# Green Screen Fix - core worker
# Usage: apply.sh [--force]
#   (no flag)  respects ENABLED from config
#   --force    applies regardless of ENABLED (WebUI "Apply now")
#
# Designed to be spawned in the background by post-fs-data.sh so boot
# is never blocked. Reaction time to the panel node appearing is kept
# sub-millisecond via an adaptive spin/poll loop.
###############################

MODDIR=${0%/*}
CONF_DIR=/data/adb/greenfix
CONF=$CONF_DIR/config
LOG=$CONF_DIR/log
STATUS=$CONF_DIR/status

FORCE=0
[ "$1" = "--force" ] && FORCE=1

log() {
  # keep log small: last write wins, cap file at ~64 lines
  echo "$(date '+%m-%d %H:%M:%S') $1" >> "$LOG"
  lines=$(wc -l < "$LOG" 2>/dev/null | tr -d ' ')
  while [ "${lines:-0}" -gt 64 ] 2>/dev/null; do
    sed -i '1d' "$LOG" 2>/dev/null || break
    lines=$((lines - 1))
  done
}

set_status() {
  echo "$1" > "$STATUS"
}

# ---------- load config (defaults: instant apply, enabled) ----------
ENABLED=1
DELAY_MS=0
VALUE=1
NODE=auto
WAIT_TIMEOUT_MS=15000

if [ -f "$CONF" ]; then
  . "$CONF"
fi

mkdir -p "$CONF_DIR"

# ---------- resolve panel node ----------
# NOTE: patterns must be inline in the `for` statement - globs stored in
# string variables are NOT expanded by POSIX sh.
resolve_node() {
  if [ "$NODE" != "auto" ] && [ -e "$NODE" ]; then
    TARGET="$NODE"
    return 0
  fi
  for candidate in \
    /sys/devices/platform/panel_drv*/backlight/panel/device/lcd/panel/fix_green_screen \
    /sys/devices/platform/*/backlight/panel/device/lcd/panel/fix_green_screen; do
    if [ -e "$candidate" ]; then
      TARGET="$candidate"
      return 0
    fi
  done
  return 1
}

# ---------- combined resolve + fast wait ----------
# Resolution must happen inside the poll loop: on many boots the panel
# driver registers its sysfs node several hundred ms into post-fs-data.
#
# Phase 1: tight spin (~tens of ms) catches the node the instant the
#          driver registers it - the common case on S9/S9+/Note9.
# Phase 2: fall back to 10ms polling until timeout.
TARGET=""
# some ancient toybox builds reject fractional sleep; detect once
SLEEP_FRAC=1
sleep 0.01 2>/dev/null || SLEEP_FRAC=0

wait_for_node() {
  i=0
  while [ "$i" -lt 300 ]; do
    resolve_node && return 0
    i=$((i + 1))
  done

  waited=0
  while [ "$waited" -lt "$WAIT_TIMEOUT_MS" ]; do
    resolve_node && return 0
    if [ "$SLEEP_FRAC" = "1" ]; then
      sleep 0.01
      waited=$((waited + 10))
    else
      # no fractional sleep available: spin instead of oversleeping
      j=0
      while [ "$j" -lt 2000 ]; do
        resolve_node && return 0
        j=$((j + 1))
      done
      waited=$((waited + 50))
    fi
  done
  resolve_node
}

apply_fix() {
  echo "$VALUE" > "$TARGET" 2>/dev/null || return 1
  chmod 664 "$TARGET" 2>/dev/null
  chown system system "$TARGET" 2>/dev/null
  return 0
}

# ---------- main ----------
if [ "$ENABLED" != "1" ] && [ "$FORCE" != "1" ]; then
  set_status "disabled"
  exit 0
fi

# honor user-configured delay before writing (0 = apply ASAP)
if [ "$DELAY_MS" -gt 0 ] 2>/dev/null; then
  set_status "waiting_delay"
  d=$((DELAY_MS / 1000)).$(printf '%03d' $((DELAY_MS % 1000)))
  sleep "$d" 2>/dev/null || sleep "$((DELAY_MS / 1000 + 1))"
fi

if wait_for_node; then
  if apply_fix; then
    set_status "applied target=$TARGET"
    log "OK: wrote $VALUE to $TARGET (delay=${DELAY_MS}ms forced=$FORCE)"
  else
    set_status "write_failed"
    log "ERROR: could not write to $TARGET"
    exit 1
  fi
else
  set_status "node_not_found"
  log "ERROR: fix_green_screen node not found within ${WAIT_TIMEOUT_MS}ms (unsupported device?)"
  exit 1
fi
