#!/system/bin/sh
# Magisk action-button entry point: apply now and report.
MODDIR=${0%/*}
echo "- Green Screen Fix: applying..."
if sh "$MODDIR/apply.sh" --force; then
  echo "- Done. Status:"
else
  echo "! Apply failed. Check /data/adb/greenfix/log"
fi
cat /data/adb/greenfix/status 2>/dev/null
