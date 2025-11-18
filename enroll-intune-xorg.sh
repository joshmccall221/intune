#!/bin/bash
# Launch intune-portal in temporary Xorg session

echo "Starting Xorg session with i3..."
echo ""
echo "After X starts:"
echo "  1. Press Mod+Enter to open a terminal (Mod = Win/Super key)"
echo "  2. In the terminal, run:"
echo "     env LD_PRELOAD=/usr/lib/libcrypto-332.so:/usr/lib/libssl-332.so /opt/microsoft/intune/bin/intune-portal"
echo "  3. Complete the enrollment"
echo "  4. Exit i3: Mod+Shift+E then confirm"
echo ""
read -p "Press Enter to start Xorg..."

startx ~/.xinitrc.intune
