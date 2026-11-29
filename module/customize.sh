#!/system/bin/sh
# Green Screen Fix - installer
SKIPUNZIP=0
DEVICE=$(getprop ro.product.device)
MODEL=$(getprop ro.product.model)
ui_print "*******************************"
ui_print "*      Green Screen Fix v3    *"
ui_print "*   by Mini_Voidyy (MIT)      *"
ui_print "*******************************"
case "$DEVICE" in
  starlte|starltexx|starltedv|starltezt|starlteduos)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy S9"
    ;;
  star2lte|star2ltexx|star2lteduos|star2ltezt)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy S9+"
    ;;
  dreamlte|dreamltexx|dreamltedv|dreamltezt|dreamlteduos)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy S8"
    ;;
  dreams2lte|dreams2ltexx|dreams2ltedv|dreams2ltezt|dreams2lteduos)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy S8+"
    ;;
  dream2lte|dream2ltexx)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy S8 Active"
    ;;
  beyond0lte|beyond0ltexx|beyond0ltedv|beyond0ltezt|beyond0lteduos)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy S10e"
    ;;
  beyond1lte|beyond1ltexx|beyond1ltedv|beyond1ltezt|beyond1lteduos)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy S10"
    ;;
  beyond2lte|beyond2ltexx|beyond2ltedv|beyond2ltezt|beyond2lteduos)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy S10+"
    ;;
  greatlte|greatltektt|greatlteks|greatltelgt|greatltexx|greatlteduos|greatltezt|greatltevzw)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy Note 9"
    ;;
  crownlte|crownqlte|crownltektt|crownltekdi|crownltektt|crownltezt|crownlteduos|crownltevzw)
    ui_print "- Detected supported device: $MODEL ($DEVICE) - Galaxy Note 9"
    ;;
  *)
    ui_print "! Device $MODEL ($DEVICE) is not in the tested list"
    ui_print "! The fix will still try the panel node at boot;"
    ui_print "! check /data/adb/greenfix/status afterwards."
    ;;
esac
CONF_DIR=/data/adb/greenfix
mkdir -p "$CONF_DIR"
if [ ! -f "$CONF_DIR/config" ]; then
  cat > "$CONF_DIR/config" <<CONFEOF
ENABLED=1
VALUE=1
NODE=auto
CONFEOF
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