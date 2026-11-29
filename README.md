# 🟢 Green Screen Fix

**v3** · A KernelSU / Magisk module that kills the AMOLED **green tint** on Galaxy **S8 / S9 / S10 / Note 9** by writing `fix_green_screen=1` to the panel driver at the earliest possible moment of boot.

> Fix originally extracted from Noble ROM 4.3. Rewritten as a clean, configurable, open-source module.

---

## ✨ Features

| Feature | Description |
|---|---|
| ⚡ **Zero-delay startup** | Applies `fix_green_screen=1` immediately at boot with zero configurable delay. 2000-iteration tight spin catches the panel node sub-millisecond. |
| 🖥️ **WebUI control panel** | Toggle on/off, delay slider, live status + log viewer, "Apply now" button. Works with KernelSU & MMRL managers. |
| 🔎 **Auto node detection** | Detects the `fix_green_screen` sysfs node across Samsung `panel_drv*` plus AOSP paths (`soc/*`, `virtual/graphics/fb0`, `class/graphics/fb0`, `msm_fb*`, `exynos-fb.*`). |
| 🛡️ **Safety net** | A one-shot `service.sh` verify/reapply pass catches races where the panel re-registers after early boot. |
| 🧹 **Clean install/uninstall** | Installer detects your device and writes a default config; uninstaller removes everything and restores stock value. |
| 📄 **MIT licensed** | Free to use, modify, redistribute. |

## 📱 Supported devices

- Galaxy S8 (`dreamlte*`, `dreams2lte*`, `dream2lte*`)
- Galaxy S9 (`starlte*`, `star2lte*`)
- Galaxy S10 (`beyond0lte*`, `beyond1lte*`, `beyond2lte*` + KR variants)
- Galaxy Note 9 (`greatlte*`, `crownlte*`)

Other Exynos devices with a `panel_drv` node *may* work — flash and check `/data/adb/greenfix/status`.

## 📦 Installation

1. Root your device with [KernelSU](https://github.com/tiann/KernelSU), [Magisk](https://github.com/topjohnwu/Magisk) or APatch.
2. Grab the latest `Green-Screen-Fix-v3.zip` from [Releases](../../releases).
3. Flash it in your root manager.
4. Reboot.

### Requirements
- Android 8.0+
- Root (KernelSU / Magisk / APatch)

## 🕹️ Usage

### WebUI (recommended)
Open your manager app → **Green Screen Fix** → **WebUI**:

- **Fix enabled** — master toggle
- **Apply now** — write immediately without rebooting
- Live status dot + log viewer

### Manual config
Edit `/data/adb/greenfix/config`:

```sh
ENABLED=1            # 1 = apply fix on boot, 0 = disabled
VALUE=1              # value written to the node
NODE=auto            # or an explicit sysfs path
```

Status is written to `/data/adb/greenfix/status`, logs to `/data/adb/greenfix/log`.

### Magisk action button
Long-press the module's action button (or use the manager UI) to run **Apply now** from recovery-less environments.

## 🔬 How it works

Samsung's Exynos panels expose a debug node:

```
/sys/devices/platform/panel_drv*/backlight/panel/device/lcd/panel/fix_green_screen
```

Writing `1` makes the display driver compensate the green shift that these AMOLED panels develop as they age (most visible at low brightness). The module:

1. Spawns its worker from `post-fs-data.sh` **in the background** (zero boot impact).
2. Tight-spins to catch the node the instant the driver registers it, then falls back to brief polling.
3. Writes the configured value, fixes permissions, records status/log.
4. `service.sh` does a single idempotent verify/reapply as a safety net.

## 🧰 Building from source

Compress the **contents** of `module/` (files at zip root) into a `.zip` named `Green-Screen-Fix-v3.zip`.

## 🙏 Credits

- Original fix extracted from **Noble ROM 4.3** by Mini_Voidyy
- Everyone testing on S8/S9/S10/Note 9 hardware

## ⚠️ Disclaimer

This software modifies a display driver debug node. Use at your own risk. The authors are not responsible for any damage.

## 📄 License

[MIT](LICENSE)