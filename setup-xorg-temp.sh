#!/bin/bash
# Set up a minimal temporary Xorg environment for intune-portal enrollment
set -e

echo "=========================================="
echo "  Temporary Xorg Setup for Intune"
echo "=========================================="
echo ""
echo "This will install a minimal Xorg environment"
echo "so you can enroll with intune-portal."
echo ""
echo "After enrollment, you can uninstall these"
echo "packages and return to Hyprland."
echo ""
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 1
fi

echo ""
echo "[1/3] Installing minimal Xorg environment..."
sudo pacman -S --needed xorg-server xorg-xinit i3-wm dmenu xterm

echo ""
echo "[2/3] Creating .xinitrc for i3..."
cat > ~/.xinitrc.intune << 'EOF'
#!/bin/sh

# Start i3 window manager
exec i3
EOF
chmod +x ~/.xinitrc.intune

echo ""
echo "[3/3] Creating enrollment launcher..."
cat > ~/enroll-intune-xorg.sh << 'EOF'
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
EOF
chmod +x ~/enroll-intune-xorg.sh

echo ""
echo "=========================================="
echo "  Setup Complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo ""
echo "  1. Log out of Hyprland completely"
echo ""
echo "  2. Switch to TTY (Ctrl+Alt+F2)"
echo ""
echo "  3. Login and run:"
echo "     ~/enroll-intune-xorg.sh"
echo ""
echo "  4. In the i3 session:"
echo "     - Press Mod+Enter (Mod = Windows/Super key) to open terminal"
echo "     - Run the enrollment command shown"
echo ""
echo "  5. After enrollment, exit i3 and return to Hyprland"
echo ""
echo "To uninstall after enrollment:"
echo "  sudo pacman -Rns xorg-server xorg-xinit i3-wm dmenu xterm"
echo ""
