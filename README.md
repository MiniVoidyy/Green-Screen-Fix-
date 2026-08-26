# 🟢 Green Screen Fix

**v1** · A KernelSU / Magisk module that kills the AMOLED **green tint** on Galaxy **S9 / S9+ / Note 9** by writing `fix_green_screen=1` to the panel driver at the earliest possible moment of boot.

> Fix originally extracted from Noble ROM 4.3. Rewritten as a clean, configurable, open-source module.

---

## ✨ Features

| Feature | Description |
|---|---|
| ⚡ **Ultra-fast boot apply** | Runs from `post-fs-data`, spawned in the background so boot is never blocked. An adaptive spin/poll loop reacts to the panel node within milliseconds of it appearing. |
| ⏱️ **Configurable delay** | Set an extra delay (0–30000 ms) before the fix is written, via WebUI slider or config file. Default `0` = apply ASAP. |
| 🖥️ **WebUI control panel** | Toggle on/off, delay slider, live status + log viewer, "Apply now" button. Works with KernelSU & MMRL managers. |
| 🔎 **Auto node detection** | Detects the `fix_green_screen` sysfs node across panel driver paths — no hardcoded device assumptions. |
| 🛡️ **Safety net** | A one-shot `service.sh` verify/reapply pass catches races where the panel re-registers after early boot. |
| 🧹 **Clean install/uninstall** | Installer detects your device and writes a default config; uninstaller removes everything and restores stock value. |
| 📄 **MIT licensed** | Free to use, modify, redistribute. |

## 📱 Supported devices

- Galaxy S9 (`starlte`) — tested community reports
- Galaxy S9+ (`star2lte`)
- Galaxy Note 9 (`crownlte` / `greatlte`) — ✅ tested by the author

Other Exynos devices with a `panel_drv` node *may* work — flash and check `/data/adb/greenfix/status`.

## 📦 Installation

1. Root your device with [KernelSU](https://github.com/tiann/KernelSU), [Magisk](https://github.com/topjohnwu/Magisk) or APatch.
2. Grab the latest `Green-Screen-Fix-v1.zip` from [Releases](../../releases).
3. Flash it in your root manager.
4. Reboot.

### Requirements
- Android 8.0+
- Root (KernelSU / Magisk / APatch)

## 🕹️ Usage

### WebUI (recommended)
Open your manager app → **Green Screen Fix** → **WebUI**:

- **Fix enabled** — master toggle
- **Apply delay** — slider for extra wait before writing (default `0 ms` = fastest)
- **Advanced** — custom value, custom node path, timeout
- **⚡ Apply now** — write immediately without rebooting
- Live status dot + last 30 log lines

### Manual config
Edit `/data/adb/greenfix/config`:

```sh
ENABLED=1            # 1 = apply fix on boot, 0 = disabled
DELAY_MS=0           # extra delay before writing (ms)
VALUE=1              # value written to the node
NODE=auto            # or an explicit sysfs path
WAIT_TIMEOUT_MS=15000  # how long to wait for the node at boot
```

Status is written to `/data/adb/greenfix/status`, logs to `/data/adb/greenfix/log`.

### Magisk action button
Long-press the module's action button (or use the manager UI) to run **Apply now** from recovery-less environments.

## 🔬 How it works

Samsung's Exynos 9810 panels expose a debug node:

```
/sys/devices/platform/panel_drv@001/backlight/panel/device/lcd/panel/fix_green_screen
```

Writing `1` makes the display driver compensate the green shift that these AMOLED panels develop as they age (most visible at low brightness). The module:

1. Spawns its worker from `post-fs-data.sh` **in the background** (zero boot impact).
2. Tight-spins (~tens of ms) to catch the node the instant the driver registers it, then falls back to 10 ms polling until a 15 s timeout.
3. Writes the configured value, fixes permissions, records status/log.
4. `service.sh` does a single idempotent verify/reapply as a safety net.

## 🧰 Building from source

PowerShell (Windows):

```powershell
./build.ps1
```

or plain zip: compress the **contents** of `module/` (files at zip root) into a `.zip`.

CI builds a release zip automatically on every tag push (see `.github/workflows/build.yml`).

## 🙏 Credits

- Original fix extracted from **Noble ROM 4.3** by Mini_Voidyy
- Everyone testing on S9/S9+/Note 9 hardware

## ⚠️ Disclaimer

This software modifies a display driver debug node. Use at your own risk. The authors are not responsible for any damage.

## 📄 License

[MIT](LICENSE)
