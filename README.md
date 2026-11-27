<div align="center">

# ✨ Tada Panel ✨

### *A minimal, rounded, Material You-inspired Control Center for KDE Plasma 6*

[![KDE Plasma 6 Compatible](https://img.shields.io/badge/KDE_Plasma-6.0+-blue?style=for-the-badge&logo=kde)](https://kde.org)
[![License: GPLv3](https://img.shields.io/badge/License-GPLv3-success?style=for-the-badge)](https://www.gnu.org/licenses/gpl-3.0)
[![Platform](https://img.shields.io/badge/Platform-Arch%20%7C%20Linux-informational?style=for-the-badge&logo=linux)](https://github.com/AsifXdroid/Tada-Panel)

<br/>

<img src="./assets/preview.png" alt="Tada Panel Preview" width="460" style="border-radius: 16px; box-shadow: 0 8px 32px rgba(0,0,0,0.4);" />

<br/>
<br/>

</div>

---

## 🌟 Overview

**Tada Panel** brings the modern, rounded, fluid design of mobile and rice control decks directly to your **KDE Plasma 6** desktop. It acts as an all-in-one hub for system monitoring, audio, brightness, connectivity, session controls, and quick toggles.

---

## ✨ Features

- **Hero Status Header**: User avatar, `user@hostname`, live uptime, load averages, and an elegant clock.
- **System Vitals Card**:
  - Real-time CPU % + GHz clock frequency.
  - Temperature pill with dynamic color alerts.
  - Live auto-scaled CPU activity sparkline graph.
  - Memory consumption bar and battery percentage.
- **Two-Zone Connection Tiles**:
  - **Wi-Fi**: Quick status + signal strength, with an expandable detailed network picker.
  - **Bluetooth**: Radio toggle + paired devices list with one-tap connect/disconnect.
- **Power Profile Selector**: 3-way segmented pill (`Power Saver`, `Balanced`, `Performance`) powered by `powerprofilesctl`.
- **Media Controls**: Live album art, track title, artist name, and transport controls (prev, play/pause, next) using `playerctl`.
- **Level Sliders**: Volume and screen brightness with smooth debounced dragging, wheel adjustment, and quick mute toggle.
- **Quick Toggles Row**:
  - ☕ **Caffeine**: Inhibit idle and sleep modes via `systemd-inhibit`.
  - 🌙 **Night Light**: Quick toggle for KDE Night Color.
  - 🔕 **Do Not Disturb**: Toggle KDE notification popups.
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
git clone https://github.com/AsifXdroid/Tada-Panel.git
cd Tada-Panel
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

---

<div align="center">
Made with ❤️ for KDE Plasma 6
</div>
