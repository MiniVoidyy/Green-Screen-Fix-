#!/system/bin/sh
# Green Screen Fix - installer
SKIPUNZIP=0

DEVICE=$(getprop ro.product.device)
MODEL=$(getprop ro.product.model)

ui_print "*******************************"
ui_print "*      Green Screen Fix v1    *"
ui_print "*   by Mini_Voidyy (MIT)      *"
ui_print "*******************************"

case "$DEVICE" in
  starlte|starltexx|star2lte|star2ltexx|greatlte|greatltektt|greatlteks|crownlte|crownqlte*)
    ui_print "- Detected supported device: $MODEL ($DEVICE)"
    ;;
  *)
    ui_print "! Device $MODEL ($DEVICE) is not in the tested list"
    ui_print "! (Galaxy S9 / S9+ / Note 9)."
    ui_print "! The fix will still try the panel node at boot;"
    ui_print "! check /data/adb/greenfix/status afterwards."
    ;;
esac

# default config: enabled, zero delay = fastest possible apply
CONF_DIR=/data/adb/greenfix
mkdir -p "$CONF_DIR"
if [ ! -f "$CONF_DIR/config" ]; then
  cat > "$CONF_DIR/config" <<EOF
ENABLED=1
DELAY_MS=0
VALUE=1
NODE=auto
WAIT_TIMEOUT_MS=15000
EOF
fi

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm_recursive "$MODPATH/webroot" 0 0 0755 0644
set_perm "$MODPATH/apply.sh"        0 0 0755
set_perm "$MODPATH/service.sh"      0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/action.sh"       0 0 0755

ui_print "- Config stored at $CONF_DIR/config"
ui_print "- Open KernelSU/MMRL WebUI for the control panel"
ui_print "- Reboot to apply. Enjoy!"
