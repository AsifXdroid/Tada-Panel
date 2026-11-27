# Tada Panel

A minimal, rounded, Material You-inspired Control Center widget designed for **KDE Plasma 6**.

![Plasma 6 Compatible](https://img.shields.io/badge/KDE_Plasma-6.0+-blue?logo=kde)
![License](https://img.shields.io/badge/license-GPLv3-green)

---

## ✨ Features

- **Hero System Row**: User avatar initial, username@host, system uptime, load averages, and clock.
- **Vitals Card**: Real-time CPU usage % + GHz clock, CPU temp pill, live auto-scaled CPU sparkline graph, memory progress bar, and battery stats.
- **Two-Zone Connection Tiles**:
  - **Wi-Fi**: Quick status + signal strength with an expandable detailed network picker.
  - **Bluetooth**: Radio toggle + paired devices list with one-tap connect/disconnect.
- **Power Profile Selector**: 3-way segmented pill (`Power Saver`, `Balanced`, `Performance`) mapped to `powerprofilesctl`.
- **Media Controls**: Live album art, track title, artist name, and transport controls (previous, play/pause, next) using `playerctl`.
- **Level Sliders**: Volume and Screen Brightness with debounced drag response, wheel adjustment, and mute toggle.
- **Quick Toggles**:
  - **Caffeine**: Inhibit idle/sleep via `systemd-inhibit`.
  - **Night Light**: Toggle KDE Night Color.
  - **DND**: Toggle KDE Do Not Disturb notifications.
- **Grouped Power Bar**: Hold-to-confirm (500ms safety fill) for **Lock**, **Sleep**, **Logout**, **Restart**, and **Power Off**.
- **Desktop Refresh Action**: Header refresh button restarts `plasmashell` without terminating any open user applications.

---

## 📦 Requirements & Dependencies

- **KDE Plasma 6**
- `pipewire` / `wireplumber` (`wpctl` for volume)
- `brightnessctl` (for screen brightness)
- `networkmanager` (`nmcli` for Wi-Fi)
- `bluez` / `bluez-utils` (`bluetoothctl` for Bluetooth)
- `power-profiles-daemon` (`powerprofilesctl`)
- `playerctl` (for media controls)
- Fonts: `Fraunces`, `Space Grotesk`, `SpaceMono Nerd Font`, and `Material Symbols Rounded`

---

## 🚀 Installation

### Option 1: One-Line Installer Script
Clone this repository and run:
```bash
./install.sh
```

### Option 2: Install via `kpackagetool6` (.plasmoid package)
```bash
kpackagetool6 --type Plasma/Applet --install org.tada.panel.plasmoid
# Or if upgrading an existing installation:
kpackagetool6 --type Plasma/Applet --upgrade org.tada.panel.plasmoid
```

### Option 3: Manual Installation
Copy the `package` folder to your local Plasma plasmoids directory:
```bash
mkdir -p ~/.local/share/plasma/plasmoids/org.tada.panel
cp -r package/* ~/.local/share/plasma/plasmoids/org.tada.panel/
chmod +x ~/.local/share/plasma/plasmoids/org.tada.panel/contents/ui/*.sh
systemctl --user restart plasma-plasmashell.service
```

---

## ⌨️ Setting Keyboard Shortcut (Super + Esc)

1. Right-click the widget in your panel and click **Configure Tada Panel...** (or go to **System Settings** -> **Shortcuts**).
2. Set the global activation shortcut to `Meta+Escape`.
3. Press `Super + Esc` to toggle the panel anytime!

---

## 🗑️ Uninstallation

```bash
./uninstall.sh
```
Or:
```bash
kpackagetool6 --type Plasma/Applet --remove org.tada.panel
```
