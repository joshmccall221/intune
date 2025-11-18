#!/bin/bash
# Enrollment script optimized for Hyprland
# Forces XWayland instead of native Wayland

MAX_ATTEMPTS=100
ATTEMPT=1
DELAY=2

echo "=========================================="
echo "  Microsoft Intune Portal - Hyprland"
echo "=========================================="
echo ""
echo "Detected: Hyprland (Wayland compositor)"
echo "Using: XWayland compatibility mode"
echo ""
echo "NOTE: The README shows this was tested successfully on"
echo "      'Arch Linux + Xorg Gnome'. If this doesn't work,"
echo "      you may need to temporarily switch to an Xorg session."
echo ""
echo "Press Ctrl+C to stop"
echo ""
sleep 2

while [ $ATTEMPT -le $MAX_ATTEMPTS ]; do
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Attempt $ATTEMPT/$MAX_ATTEMPTS"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Run with XWayland compatibility
    env LD_PRELOAD=/usr/lib/libcrypto-332.so:/usr/lib/libssl-332.so \
        GDK_BACKEND=x11 \
        WAYLAND_DISPLAY="" \
        DISPLAY=:0 \
        /opt/microsoft/intune/bin/intune-portal

    EXIT_CODE=$?

    if [ $EXIT_CODE -eq 0 ]; then
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "✓ SUCCESS! intune-portal completed!"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        exit 0
    fi

    if [ $EXIT_CODE -eq 139 ]; then
        echo "⚠ SIGSEGV (exit 139) - webkit2gtk crash"
    else
        echo "⚠ Exit code $EXIT_CODE"
    fi

    if [ $ATTEMPT -lt $MAX_ATTEMPTS ]; then
        echo "Retrying in ${DELAY}s..."
        echo ""
        sleep $DELAY
    fi

    ATTEMPT=$((ATTEMPT + 1))
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "❌ Failed after $MAX_ATTEMPTS attempts"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Hyprland (Wayland) may not be compatible."
echo ""
echo "Recommended: Switch to Xorg temporarily for enrollment:"
echo ""
echo "  1. Install GNOME or another DE with Xorg support:"
echo "     sudo pacman -S gnome gdm"
echo ""
echo "  2. Log out and select 'GNOME on Xorg' at login"
echo ""
echo "  3. Run: ./intune-enroll.sh"
echo ""
echo "  4. After enrollment succeeds, you can switch back to Hyprland"
echo ""
exit 1
