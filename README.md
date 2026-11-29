# Green Screen Fix

Green Screen Fix is a KernelSU/Magisk module that removes the AMOLED green tint on Galaxy S8/S9/S10/Note 9 devices by writing fix_green_screen=1 to the panel driver at boot.

Fix extracted from Noble ROM 4.3.

## Supported devices

- Galaxy S8 (dreamlte*, dreams2lte*, dream2lte*)
- Galaxy S9 (starlte*, star2lte*)
- Galaxy S10 (beyond0lte*, beyond1lte*, beyond2lte* plus KR variants)
- Galaxy Note 9 (greatlte*, crownlte*)

Other Exynos devices with a panel_drv node may work. Check /data/adb/greenfix/status after flashing.

## Installation

1. Root your device with KernelSU, Magisk, or APatch.
2. Flash Green-Screen-Fix-v3.zip in your root manager.
3. Reboot.

Requirements: Android 8.0+, root.

## Usage

Edit /data/adb/greenfix/config:

ENABLED=1            # 1 = apply fix on boot, 0 = disabled
VALUE=1              # value written to the node
NODE=auto            # or an explicit sysfs path

Status is written to /data/adb/greenfix/status, logs to /data/adb/greenfix/log.

Long-press the module action button in your manager app to run Apply now without rebooting.

## How it works

Samsung Exynos panels expose a debug node:

/sys/devices/platform/panel_drv*/backlight/panel/device/lcd/panel/fix_green_screen

Writing 1 compensates the green shift these AMOLED panels develop over time. The module:

1. Spawns its worker from post-fs-data.sh in the background.
2. Runs a tight spin to catch the node the instant the driver registers it, then falls back to brief polling.
3. Writes the configured value, fixes permissions, records status/log.
4. service.sh performs a single idempotent verify/reapply pass.

## Building from source

Compress the contents of module/ (files at zip root) into a .zip named Green-Screen-Fix-v3.zip.

## Credits

Original fix extracted from Noble ROM 4.3 by Mini_Voidyy.

## Disclaimer

This software modifies a display driver debug node. Use at your own risk. The authors are not responsible for any damage.

## License

MIT License