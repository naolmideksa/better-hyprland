#!/usr/bin/env bash
# ==============================================================================
#  BETTER-HYPRLAND - Complete Floating-First Desktop Setup Installer
#  Turns a fresh Hyprland install into a KDE / Windows / macOS-style floating
#  desktop: native minimization, smart snapping, traffic-light titlebars,
#  Noctalia pill bar + dock, Quickshell lockscreen, and crisp adaptive scaling
#  that looks right on every screen size.
# ==============================================================================

set -e

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/better-hyprland-backup-$(date +%Y%m%d_%H%M%S)"

echo -e "${CYAN}${BOLD}"
echo "  ╔════════════════════════════════════════════════════════════╗"
echo "  ║                B E T T E R - H Y P R L A N D               ║"
echo "  ║         Floating-First Desktop Environment Installer       ║"
echo "  ╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# 1. Distro & AUR helper check
echo -e "${YELLOW}[1/6] Checking system environment...${NC}"
if ! command -v pacman &>/dev/null; then
    echo -e "${RED}Error: This setup is designed for Arch Linux / CachyOS / EndeavourOS.${NC}"
    exit 1
fi

AUR_HELPER=""
if command -v yay &>/dev/null; then
    AUR_HELPER="yay"
elif command -v paru &>/dev/null; then
    AUR_HELPER="paru"
else
    echo -e "${YELLOW}Installing yay AUR helper...${NC}"
    sudo pacman -S --needed --noconfirm base-devel git
    git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
    (cd /tmp/yay-bin && makepkg -si --noconfirm)
    AUR_HELPER="yay"
fi

# 2. Dependencies
echo -e "${YELLOW}[2/6] Installing dependencies...${NC}"
PACKAGES=(
    # Core & Shell
    hyprland
    hyprland-headers
    noctalia
    quickshell
    kitty
    nautilus
    swash
    xdg-desktop-portal-hyprland
    adw-gtk-theme
    adwaita-icon-theme
    adwaita-fonts
    qt6ct
    librsvg
    # SDDM & lockscreen deps
    sddm
    qt6-5compat
    qt6-declarative
    qt6-svg
    # Desktop utilities & clipboard
    wl-clipboard
    cliphist
    grim
    slurp
    hyprpicker
    brightnessctl
    wireplumber
    # Build deps for the C++ plugins
    base-devel
    cmake
    make
    gcc
    pkg-config
    pixman
    libdrm
    libinput
    systemd-libs
    wayland
    libxkbcommon
    lua
)

$AUR_HELPER -S --needed --noconfirm "${PACKAGES[@]}" 2>/dev/null || {
    echo -e "${YELLOW}Some packages unavailable; installing the essential core...${NC}"
    $AUR_HELPER -S --needed --noconfirm hyprland hyprland-headers noctalia quickshell kitty nautilus qt6ct sddm qt6-5compat qt6-declarative cmake make gcc pkg-config || true
}

# 3. Backup existing configs
echo -e "${YELLOW}[3/6] Backing up existing configs to ${BACKUP_DIR}...${NC}"
mkdir -p "$BACKUP_DIR"
for cfg in hypr noctalia qylock kitty qt6ct; do
    if [ -d "$HOME/.config/$cfg" ]; then
        cp -r "$HOME/.config/$cfg" "$BACKUP_DIR/"
    fi
done
if [ -d "$HOME/.local/share/quickshell-lockscreen" ]; then
    cp -r "$HOME/.local/share/quickshell-lockscreen" "$BACKUP_DIR/"
fi
if [ -f "$HOME/.local/state/noctalia/settings.toml" ]; then
    mkdir -p "$BACKUP_DIR/state_noctalia"
    cp "$HOME/.local/state/noctalia/settings.toml" "$BACKUP_DIR/state_noctalia/"
fi

# 4. Deploy configurations & assets
echo -e "${YELLOW}[4/6] Deploying configs, themes and wallpapers...${NC}"
mkdir -p "$HOME/.config"
mkdir -p "$HOME/.local/state/noctalia"
mkdir -p "$HOME/.local/share/quickshell-lockscreen"
mkdir -p "$HOME/.local/share/icons/hicolor/scalable/apps"
mkdir -p "$HOME/.local/share/applications"
mkdir -p "$HOME/Pictures"

cp -r "$REPO_DIR/config/hypr" "$HOME/.config/"
cp -r "$REPO_DIR/config/noctalia" "$HOME/.config/"
cp -r "$REPO_DIR/config/qylock" "$HOME/.config/"
cp -r "$REPO_DIR/config/kitty" "$HOME/.config/"
cp -r "$REPO_DIR/config/qt6ct" "$HOME/.config/"
cp -f "$REPO_DIR/config/kdeglobals" "$HOME/.config/" 2>/dev/null || true

# Substitute user home in qt6ct and noctalia
sed -i "s|__HOME__|$HOME|g" "$HOME/.config/qt6ct/qt6ct.conf" 2>/dev/null || true

cp -f "$REPO_DIR/local/state/noctalia/settings.toml" "$HOME/.local/state/noctalia/"
sed -i "s|__HOME__|$HOME|g" "$HOME/.local/state/noctalia/settings.toml"

# ── Adaptive Display Scaling ─────────────────────────────────────────────────
# A fresh Hyprland install usually looks "zoomed in", giant, or blurry because
# it guesses the UI scale. Here we detect the primary output and its native
# resolution, then tune the shell (bar / dock / lockscreen / control center) so
# it looks proportionate on ANY screen — from a 1366x768 netbook up to 4K —
# while the compositor stays at crisp integer scaling (no fractional blur).
NOCT_SETTINGS="$HOME/.local/state/noctalia/settings.toml"
PRIMARY_MON=""
DISP_W=1920
DISP_H=1080

if [ -d /sys/class/drm ]; then
    for cand in eDP-1 LVDS-1 HDMI-A-1 HDMI-A-2 DP-1 DP-2 DP-3; do
        if [ -e "/sys/class/drm/$cand" ]; then PRIMARY_MON="$cand"; break; fi
    done
    if [ -z "$PRIMARY_MON" ]; then
        PRIMARY_MON=$(ls -d /sys/class/drm/card*-* 2>/dev/null | grep -E '(eDP|LVDS|HDMI|DP)' | head -n 1 | sed 's/.*card[0-9]*-//' || true)
    fi
    if [ -n "$PRIMARY_MON" ] && [ -f "/sys/class/drm/$PRIMARY_MON/modes" ]; then
        MODE=$(head -n 1 "/sys/class/drm/$PRIMARY_MON/modes")
        DISP_W=$(echo "$MODE" | cut -d'x' -f1 | tr -cd '0-9')
        DISP_H=$(echo "$MODE" | cut -d'x' -f2 | tr -cd '0-9')
    fi
fi

[ -z "$PRIMARY_MON" ] && PRIMARY_MON="eDP-1"
{ [ -z "$DISP_W" ] || [ "$DISP_W" -eq 0 ]; } && DISP_W=1920
{ [ -z "$DISP_H" ] || [ "$DISP_H" -eq 0 ]; } && DISP_H=1080

echo -e "${CYAN}→ Display detected: ${PRIMARY_MON} @ ${DISP_W}x${DISP_H}${NC}"

# Point the configs + shell at the real output
if [ "$PRIMARY_MON" != "eDP-1" ]; then
    sed -i "s/eDP-1/$PRIMARY_MON/g" "$NOCT_SETTINGS" 2>/dev/null || true
fi
sed -i "s/MONITOR1 = \"\"/MONITOR1 = \"$PRIMARY_MON\"/g" "$HOME/.config/hypr/config/variables.lua" 2>/dev/null || true

# Tune shell UI per resolution tier. Compositor scale stays 1 (crisp); we scale
# the shell's own metrics so nothing looks giant on small panels or tiny on 4K.
tune() { sed -i "s/$1/$2/g" "$NOCT_SETTINGS" 2>/dev/null || true; }
if [ "$DISP_H" -le 800 ]; then
    echo -e "${YELLOW}→ Compact display (<=800p). Zooming the UI out so it fits...${NC}"
    tune 'ui_scale = 0.95'      'ui_scale = 0.82'
    tune 'icon_size = 46'       'icon_size = 34'
    tune 'thickness = 26'       'thickness = 20'
    tune 'box_width = 720.0'    'box_width = 480.0'
    tune 'width = 780'          'width = 560'
elif [ "$DISP_H" -le 1080 ]; then
    echo -e "${YELLOW}→ Standard display (900p/1080p). Applying baseline sizing...${NC}"
    tune 'ui_scale = 0.95'      'ui_scale = 0.92'
elif [ "$DISP_H" -ge 2000 ]; then
    echo -e "${YELLOW}→ High-DPI display (4K). Enlarging shell UI for readability...${NC}"
    tune 'ui_scale = 0.95'      'ui_scale = 1.10'
    tune 'icon_size = 46'       'icon_size = 56'
    tune 'thickness = 26'       'thickness = 32'
    tune 'box_width = 720.0'    'box_width = 820.0'
else
    echo -e "${YELLOW}→ QHD+ display. Slight UI bump for comfort...${NC}"
    tune 'ui_scale = 0.95'      'ui_scale = 1.00'
    tune 'icon_size = 46'       'icon_size = 50'
fi

# Keep XWayland apps crisp: render at native res instead of blurry upscaling.
if ! grep -q "force_zero_scaling" "$HOME/.config/hypr/xdph.conf" 2>/dev/null; then
    printf '\nxwayland:force_zero_scaling = true\n' >> "$HOME/.config/hypr/xdph.conf"
fi

# GPU tier: lock 60 FPS + bypass blur/shadows on legacy Intel IGPs
if command -v lspci &>/dev/null; then
    VGA=$(lspci | grep -Ei 'vga|3d|display' || true)
    if echo "$VGA" | grep -qi 'Intel' && ! echo "$VGA" | grep -qiE 'Iris|Arc'; then
        echo -e "${YELLOW}→ Legacy Intel IGP detected. Enabling locked-60FPS performance profile...${NC}"
        echo "performance" > "$HOME/.config/hypr/profile.conf"
    else
        [ ! -f "$HOME/.config/hypr/profile.conf" ] && echo "quality" > "$HOME/.config/hypr/profile.conf"
    fi
else
    [ ! -f "$HOME/.config/hypr/profile.conf" ] && echo "quality" > "$HOME/.config/hypr/profile.conf"
fi

# Copy Quickshell lockscreen files
cp -r "$REPO_DIR/local/share/quickshell-lockscreen/"* "$HOME/.local/share/quickshell-lockscreen/"
chmod +x "$HOME/.local/share/quickshell-lockscreen/lock.sh"

# Install SDDM theme system-wide with sudo
if [ -d "$REPO_DIR/local/share/sddm-themes/material-you-dark" ]; then
    echo -e "${YELLOW}Configuring SDDM Material You Dark theme...${NC}"
    sudo mkdir -p /usr/share/sddm/themes
    sudo cp -rf "$REPO_DIR/local/share/sddm-themes/material-you-dark" /usr/share/sddm/themes/
    sudo mkdir -p /etc/sddm.conf.d
    cat << 'EOF' | sudo tee /etc/sddm.conf.d/10-theme.conf > /dev/null
[Theme]
Current=material-you-dark
EOF
    echo -e "${GREEN}✓ SDDM theme installed and enabled.${NC}"
fi

# Copy Icons & Applications
cp -rf "$REPO_DIR/local/share/icons/"* "$HOME/.local/share/icons/" 2>/dev/null || true
cp -rf "$REPO_DIR/local/share/applications/"* "$HOME/.local/share/applications/" 2>/dev/null || true

# Copy wallpapers to ~/Pictures
cp -f "$REPO_DIR/assets/wallpapers/"* "$HOME/Pictures/" 2>/dev/null || true

# Make scripts executable
chmod +x "$HOME/.config/hypr/scripts/"*.sh 2>/dev/null || true

# 5. Build Hyprland plugins against your exact compositor ABI
echo -e "${YELLOW}[5/6] Compiling Hyprland plugins for your compositor ABI...${NC}"
HYPR_PLUGINS_DIR="$HOME/.config/hypr/plugins"

if [ -d "$HYPR_PLUGINS_DIR/hyprbars" ]; then
    echo "Compiling hyprbars (titlebars + traffic-light buttons)..."
    if (cd "$HYPR_PLUGINS_DIR/hyprbars" && make clean 2>/dev/null && make all); then
        cp -f "$HYPR_PLUGINS_DIR/hyprbars/hyprbars.so" "$HYPR_PLUGINS_DIR/hyprbars.so" 2>/dev/null || true
        echo -e "${GREEN}✓ hyprbars compiled successfully.${NC}"
    else
        echo -e "${RED}Warning: hyprbars compilation failed. Ensure hyprland-headers matches your Hyprland version, then re-run.${NC}"
    fi
fi

if [ -d "$HYPR_PLUGINS_DIR/kyprland" ]; then
    echo "Compiling kyprland (native minimization + keep-on-top engine)..."
    if (cd "$HYPR_PLUGINS_DIR/kyprland" && make clean 2>/dev/null && make all); then
        cp -f "$HYPR_PLUGINS_DIR/kyprland/kyprland.so" "$HYPR_PLUGINS_DIR/kyprland.so" 2>/dev/null || true
        echo -e "${GREEN}✓ kyprland compiled successfully.${NC}"
    else
        echo -e "${RED}Warning: kyprland compilation failed. Falling back to native Hyprland special-workspace minimization.${NC}"
    fi
fi

# 6. Refresh caches & reload
echo -e "${YELLOW}[6/6] Refreshing caches and reloading desktop...${NC}"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true

if command -v hyprctl &>/dev/null; then
    hyprctl reload config-only 2>/dev/null || true
fi

if command -v noctalia &>/dev/null; then
    noctalia msg config-reload 2>/dev/null || true
    noctalia msg dock-reload 2>/dev/null || true
fi

echo -e "\n${GREEN}${BOLD}✓ Installation Complete!${NC}"
echo -e "${CYAN}Features active:"
echo " - Crisp Adaptive Scaling (tuned for ${DISP_W}x${DISP_H}, sharp on any screen)"
echo " - Universal Floating Windows & Contextual Snapping"
echo " - Hyprbars Traffic-Light Buttons (Close, Maximize, Minimize, Keep-On-Top)"
echo " - SDDM & Quickshell Lockscreen (Material You Dark)"
echo " - Noctalia Floating Pill Top Bar & Smart Auto-Hiding Bottom Dock"
echo " - Native Minimization Engine with seamless fallback"
echo -e "${NC}\nEnjoy your Better Hyprland desktop! 🪟🚀"