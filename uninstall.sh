#!/usr/bin/env bash
# ==============================================================================
#  BETTER-HYPRLAND - Rollback & Uninstaller Script
#  Restores your previous desktop configurations from automatic backup.
# ==============================================================================

set -e

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${CYAN}${BOLD}=== Better Hyprland Rollback ===${NC}\n"

# Locate newest backup directory
BACKUP_DIR=$(find "$HOME/.config" -maxdepth 1 -name "better-hyprland-backup-*" -type d 2>/dev/null | sort -r | head -n 1)

if [ -z "$BACKUP_DIR" ] || [ ! -d "$BACKUP_DIR" ]; then
    echo -e "${RED}Error: No backup directory found in ~/.config/better-hyprland-backup-*${NC}"
    echo "Nothing to restore automatically."
    exit 1
fi

echo -e "${YELLOW}Found latest backup: ${BOLD}$BACKUP_DIR${NC}"
read -p "Do you want to restore this backup? [y/N] " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Rollback cancelled."
    exit 0
fi

echo -e "\n${YELLOW}Restoring previous configurations...${NC}"

# Restore user configs
for cfg in hypr noctalia qylock kitty qt6ct; do
    if [ -d "$BACKUP_DIR/$cfg" ]; then
        rm -rf "$HOME/.config/$cfg"
        cp -r "$BACKUP_DIR/$cfg" "$HOME/.config/"
        echo -e "${GREEN}✓ Restored ~/.config/$cfg${NC}"
    fi
done

if [ -d "$BACKUP_DIR/quickshell-lockscreen" ]; then
    rm -rf "$HOME/.local/share/quickshell-lockscreen"
    cp -r "$BACKUP_DIR/quickshell-lockscreen" "$HOME/.local/share/"
    echo -e "${GREEN}✓ Restored ~/.local/share/quickshell-lockscreen${NC}"
fi

if [ -f "$BACKUP_DIR/state_noctalia/settings.toml" ]; then
    mkdir -p "$HOME/.local/state/noctalia"
    cp -f "$BACKUP_DIR/state_noctalia/settings.toml" "$HOME/.local/state/noctalia/"
    echo -e "${GREEN}✓ Restored ~/.local/state/noctalia/settings.toml${NC}"
fi

# Remove SDDM theme override if present
if [ -f "/etc/sddm.conf.d/10-theme.conf" ]; then
    echo -e "${YELLOW}Removing SDDM theme override...${NC}"
    sudo rm -f "/etc/sddm.conf.d/10-theme.conf" 2>/dev/null || true
    echo -e "${GREEN}✓ SDDM theme override removed.${NC}"
fi

# Reload compositor
if command -v hyprctl &>/dev/null; then
    hyprctl reload config-only 2>/dev/null || true
fi

if command -v noctalia &>/dev/null; then
    noctalia msg config-reload 2>/dev/null || true
fi

echo -e "\n${GREEN}${BOLD}✓ Rollback complete! Your previous configuration has been restored.${NC}"
