#!/usr/bin/env bash
# ==============================================================================
# Better Hyprland Profile Switcher: quality | performance
# Quality: Full 4-pass Kawase blur, drop shadows, 10px rounded corners.
# Performance: 60 FPS locked, blur disabled, shadows disabled, 1px border.
# ==============================================================================

CONF="$HOME/.config/hypr/profile.conf"
PROFILE="${1:-}"

if [ "$PROFILE" = "performance" ] || [ "$PROFILE" = "perf" ]; then
    echo "performance" > "$CONF"
    command -v hyprctl &>/dev/null && hyprctl reload config-only 2>/dev/null || true
    echo "✓ Switched to Performance Mode (60 FPS, blur & shadows disabled)."
elif [ "$PROFILE" = "quality" ] || [ "$PROFILE" = "high" ]; then
    echo "quality" > "$CONF"
    command -v hyprctl &>/dev/null && hyprctl reload config-only 2>/dev/null || true
    echo "✓ Switched to Quality Mode (Full Kawase blur & drop shadows enabled)."
else
    CUR=$(cat "$CONF" 2>/dev/null || echo "quality")
    echo "Current Better Hyprland Profile: $CUR"
    echo "Usage: $(basename "$0") [quality|performance]"
fi
