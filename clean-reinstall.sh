#!/bin/bash
# Complete clean uninstall and reinstall of Microsoft Intune components
set -e

echo "=========================================="
echo "  Clean Reinstall of Microsoft Intune"
echo "=========================================="
echo ""

# Step 1: Stop all services
echo "[1/6] Stopping services..."
systemctl --user stop microsoft-identity-broker.service 2>/dev/null || true
systemctl --user disable microsoft-identity-broker.service 2>/dev/null || true
systemctl --user stop intune-agent.timer 2>/dev/null || true
systemctl --user disable intune-agent.timer 2>/dev/null || true
sudo systemctl stop microsoft-identity-device-broker.service 2>/dev/null || true

echo "✓ Services stopped"
echo ""

# Step 2: Uninstall packages
echo "[2/6] Uninstalling packages..."
echo "You'll need to confirm with sudo password..."
sudo pacman -Rns --noconfirm intune-portal-bin intune-portal-bin-debug microsoft-identity-broker-bin microsoft-identity-broker-bin-debug 2>/dev/null || true

echo "✓ Packages uninstalled"
echo ""

# Step 3: Clear all data
echo "[3/6] Clearing all Microsoft data..."

# Clear intune-portal data
rm -rf ~/.Microsoft ~/.cache/intune-portal ~/.config/intune ~/.local/share/intune-portal

# Clear device-broker data
rm -rf ~/.config/microsoft-identity-broker
sudo rm -rf /var/lib/microsoft-identity-device-broker
rm -f ~/.local/state/log/microsoft-identity-broker
rm -rf ~/.local/state/microsoft-identity-broker

# Clear old service files
rm -f ~/.config/systemd/user/microsoft-identity-broker.service
rm -f ~/.config/systemd/user/intune-agent.timer

# Recreate config directory
mkdir -p ~/.config/microsoft-identity-broker

echo "✓ All data cleared"
echo ""

# Step 4: Install dependencies
echo "[4/6] Installing/updating dependencies..."
sudo pacman -Sy --noconfirm --needed --asdeps webkit2gtk webkit2gtk-4.1 opensc gnome-keyring libsecret

echo "✓ Dependencies installed"
echo ""

# Step 5: Build and install from local PKGBUILD
echo "[5/6] Building and installing packages from local repo..."

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

cd "$SCRIPT_DIR/microsoft-identity-broker"
makepkg -si --noconfirm

cd "$SCRIPT_DIR/intune-portal"
makepkg -si --noconfirm

cd "$SCRIPT_DIR"

echo "✓ Packages installed"
echo ""

# Step 6: Run fix-libssl.sh
echo "[6/6] Applying OpenSSL fix..."
./fix-libssl.sh

echo ""
echo "=========================================="
echo "  Installation Complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "  1. Enable intune-agent timer:"
echo "     systemctl enable --user --now intune-agent.timer"
echo ""
echo "  2. Make sure /etc/os-release is set to Ubuntu (see README)"
echo ""
echo "  3. Run intune-portal to enroll:"
echo "     env LD_PRELOAD=/usr/lib/libcrypto-332.so:/usr/lib/libssl-332.so GDK_BACKEND=x11 /opt/microsoft/intune/bin/intune-portal"
echo ""
