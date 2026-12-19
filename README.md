# 🪟 Better Hyprland — Floating-First Hyprland Rice & Dotfiles

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: Wayland](https://img.shields.io/badge/Platform-Wayland-informational.svg)](https://wayland.freedesktop.org/)
[![Compositor: Hyprland](https://img.shields.io/badge/Compositor-Hyprland%200.56%2B-00aa84.svg)](https://hyprland.org/)
[![Shell: Noctalia](https://img.shields.io/badge/Shell-Noctalia-798bb2.svg)](https://noctalia.dev)
[![Lockscreen: Quickshell](https://img.shields.io/badge/Lockscreen-Quickshell%20Qylock-ed5454.svg)](https://quickshell.outfoxxed.me/)
[![Distro: Arch / CachyOS](https://img.shields.io/badge/Distro-Arch%20%7C%20CachyOS%20%7C%20EndeavourOS-1793d1.svg)](https://archlinux.org)

> **Turn a bare, over-zoomed Hyprland install into a polished floating desktop in one command.**
> Better Hyprland replaces strict tiling with an intuitive KDE / Windows / macOS-style floating
> workspace: native C++ window minimization, smart quarter & half snapping, custom traffic-light
> titlebars, a Noctalia floating pill bar + bottom dock, a Quickshell lockscreen, Material You
> theming — and **crisp adaptive scaling that automatically fits every screen size**, from a
> 1366×768 netbook to 4K.

---

![Better Hyprland floating desktop with Noctalia dock and pill top bar](assets/wallpapers/vimal-s-GBg3jyGS-Ug-unsplash.jpg)

---

## 📑 Table of Contents

- [Why Better Hyprland?](#-why-better-hyprland)
- [The Scaling Fix (read this first)](#-the-scaling-fix-read-this-first)
- [Key Features](#-key-features)
- [Keyboard & Mouse Shortcuts](#-keyboard--mouse-shortcuts)
- [Quick Installation](#-quick-installation)
- [FAQ](#-faq)
- [Technical Stack](#-technical-stack)
- [License](#-license)

---

## 💡 Why Better Hyprland?

A fresh Hyprland install is powerful but rough out of the box: windows tile aggressively, the UI
often looks **giant and blurry** ("super zoomed in"), and making it feel like a normal desktop takes
a mountain of config. **Better Hyprland** collapses all of that into a single installer:

* **The speed & fluid animations of Hyprland** with the familiarity of a traditional floating desktop.
* **True in-process minimization** via a custom C++ plugin (`kyprland.so`) — no dummy-workspace hopping.
* **Pixel-perfect snapping** that compensates for titlebars and preserves 16:9 for media & Android windows.
* **Adaptive scaling** that detects your display and sizes the whole shell to match — no more zoomed-in or tiny UI.
* **A unified modern shell** (Noctalia + Quickshell) with Material 3 dynamic color from your wallpaper.

---

## 🔍 The Scaling Fix (read this first)

Fresh Hyprland frequently looks **over-zoomed, giant, or blurry** because it guesses the UI scale and
lets XWayland apps upscale themselves. Better Hyprland fixes this three ways automatically:

1. **Crisp integer compositor scaling** — the monitor stays at `scale = 1`, so nothing is ever
   fractionally blurred. Text and edges stay razor sharp.
2. **Adaptive shell sizing** — `install.sh` reads your panel's native resolution and tunes the bar
   thickness, dock icon size, UI scale, control-center width, and lockscreen geometry to fit.
   Compact panels (≤800p) get zoomed *out*; 4K panels get a readability bump.
3. **Non-blurry XWayland** — `xwayland:force_zero_scaling = true` renders X11 apps at native
   resolution instead of blurry upscaling.

The result: a sharp, correctly-proportioned desktop on **any** screen, with zero manual tuning.

---

## 🌟 Key Features

### 🪟 Universal Floating Windows
* Every window floats by default at its natural size (KDE / Windows / macOS style).
* Smart modals: file dialogs, auth prompts, Open/Save, and screen pickers auto-float & center.
* Picture-in-Picture windows stay floating with locked aspect ratios.

### 📐 Contextual Window Snapping
* `Super + Left` / `Super + Right` — snap half-screen.
* `Super + Up` — maximize (or snap to a top corner if already tiled).
* `Super + Down` — restore / snap bottom / minimize.
* `Super + Alt + Arrows` — snap to all four corners.
* Titlebar-aware offsets and 16:9 preservation for media & Android windows.

### 🚦 Custom Hyprbars Titlebars
* Sleek 28px frameless bar with hover-revealed icons (`✕`, `□`, `−`, `^`).
* 🔴 **Close** · 🟢 **Maximize/Restore** · 🟡 **Minimize** (native) · 🔵 **Keep on Top**.
* Double-click the titlebar to maximize/restore.
* Built on an API-modernized `hyprbars` plugin that handles web-app / PWA windows correctly.

### ⚡ Kyprland Native Minimization Engine
* A C++ Hyprland plugin that hides/unmaps windows in-process — no workspace shuffling, no cursor warping.
* `Super + D` — Show Desktop (minimize all / restore all).

### 🏝️ Noctalia Pill Top Bar & ⚓ Bottom Dock
* Floating rounded capsule bar with blur, live workspace indicator, system monitors, media controls & tray.
* Auto-hiding macOS-style dock with running-app dots. `Super + B` toggles bar visibility mode.

### 🔒 Quickshell Lockscreen + SDDM
* Wayland-native `material-you-dark` lockscreen & login greeter. `Super + L` to lock.

### 🎨 Material You Theming
* Dynamic color palette extracted from your wallpaper, cascading into Kitty, Qt6ct, GTK, and Noctalia.

---

## ⌨️ Keyboard & Mouse Shortcuts

| Category | Shortcut | Action |
| :--- | :--- | :--- |
| **Window** | `Alt + F4` / `Super + Q` | Close window |
| | `Super + Up` / `Super + Page_Up` | Maximize / Restore |
| | `Super + Down` / `Super + Page_Down` | Restore / Minimize |
| | `Super + M` / `Super + Shift + M` | Minimize / Restore last |
| | `Super + D` | Show Desktop |
| | `Super + Backspace` | Isolate window (Aero Shake) |
| | `Super + Shift + P` | Picture-in-Picture |
| | `Super + Alt + P` | Toggle Keep on Top |
| | `F11` / `Super + F` | Fullscreen |
| **Snapping** | `Super + Left` / `Super + Right` | Snap half left / right |
| | `Super + Alt + Arrows` | Snap quarter corners |
| **Navigation** | `Alt + Tab` / `Super + Tab` | Window switcher |
| | `Super + Space` / `Alt + Space` | Application launcher |
| | `Super + .` | Emoji picker |
| | `Super + Enter` | Terminal |
| | `Super + E` | File manager |
| | `Super + V` | Clipboard history |
| | `Super + Shift + S` / `Print` | Snipping tool |
| | `Super + A` / `Super + N` | Quick settings / Notifications |
| | `Super + B` | Toggle top bar |
| | `Super + L` / `Ctrl + Alt + L` | Lock screen |
| | `Ctrl + Alt + Delete` | Power / session menu |
| **Mouse** | `Super + Drag` / `Super + Right-Drag` | Move / Resize window |
| | `Double-click titlebar` | Maximize / Restore |

---

## 🚀 Quick Installation

```bash
git clone https://github.com/naolmideksa/better-hyprland.git ~/better-hyprland
cd ~/better-hyprland
./install.sh
```

### What `install.sh` does
1. **Dependencies** — installs Hyprland, Noctalia, Quickshell, and build tools.
2. **Safe backup** — snapshots existing configs to `~/.config/better-hyprland-backup-<timestamp>`.
3. **Deploy** — copies configs, themes, icons, and wallpapers with your paths substituted.
4. **Adaptive scaling** — detects your display and sizes the shell to fit (see [Scaling Fix](#-the-scaling-fix-read-this-first)).
5. **Compile plugins** — builds `hyprbars` & `kyprland` against your exact Hyprland ABI.
6. **SDDM + lockscreen** — installs and enables the `material-you-dark` greeter.
7. **Live reload** — applies everything immediately.

### Performance vs. Quality
```bash
~/.config/hypr/scripts/better-profile.sh performance   # locked 60 FPS, blur/shadows off (older GPUs / battery)
~/.config/hypr/scripts/better-profile.sh quality       # full Kawase blur & drop shadows
```

### Rollback
```bash
./uninstall.sh   # restores your previous desktop from the automatic backup
```

---

## ❓ FAQ

**Can all windows really float?**
Yes — `windowrules.lua` sets `class = ".*"` → `float = true`, so every app floats like Windows/macOS/KDE while still supporting snapping and maximize.

**How does minimization avoid workspace switching?**
The native `kyprland.so` plugin hides/unmaps windows in-process, preserving position, state, and dock integration — no dummy workspaces or cursor warping.

**Why does my fresh Hyprland look zoomed in, and does this fix it?**
Fresh Hyprland guesses the UI scale and upscales XWayland apps, which looks giant and blurry. This setup pins crisp integer scaling, auto-sizes the shell to your resolution, and forces non-blurry XWayland rendering. See [The Scaling Fix](#-the-scaling-fix-read-this-first).

**Which distros are supported?**
Arch Linux, CachyOS, EndeavourOS, and Manjaro (via `pacman` + `yay`/`paru`). Any distro with Hyprland 0.50+ and Lua config can run it.

---

## 📦 Technical Stack

* **Compositor:** [Hyprland](https://hyprland.org/) (Lua configuration engine)
* **Desktop shell:** [Noctalia](https://noctalia.dev) (pill bar + bottom dock)
* **Lockscreen:** [Quickshell](https://quickshell.outfoxxed.me/) + `material-you-dark` SDDM theme
* **Plugins:** `hyprbars` (API-modernized titlebars) · `kyprland` (native minimization & keep-on-top)
* **Terminal:** Kitty · **File manager:** Nautilus
* **Theming:** Qt6ct + Adwaita Dark + Material You dynamic colors

---

## 🤝 Contributing & License

Issues and pull requests welcome on [GitHub](https://github.com/naolmideksa/better-hyprland).
Released under the [MIT License](LICENSE).

*Tags: hyprland, hyprland-dotfiles, hyprland-rice, floating-wm, wayland, hyprbars, noctalia, quickshell, cachyos, arch-linux, window-snapping, kde-plasma, material-you, scaling, linux-desktop.*