#!/bin/bash
# Final optimized retry script for intune-portal enrollment
# This handles the known "Cannot register URI scheme oneauth" SIGSEGV bug

MAX_ATTEMPTS=100
ATTEMPT=1
DELAY=2

echo "=========================================="
echo "  Microsoft Intune Portal - Auto Retry"
echo "=========================================="
echo ""
echo "This script handles the known webkit2gtk bug that causes"
echo "SIGSEGV with 'Cannot register URI scheme oneauth' error."
echo ""
echo "The README confirms: Just keep retrying, it will eventually work!"
echo ""
echo "Configuration:"
echo "  - Max attempts: $MAX_ATTEMPTS"
echo "  - Delay between retries: ${DELAY}s"
echo "  - Using: GDK_BACKEND=x11 (force X11)"
echo "  - Using: LD_PRELOAD for OpenSSL fix"
echo ""
echo "Press Ctrl+C to stop"
echo ""
sleep 2

while [ $ATTEMPT -le $MAX_ATTEMPTS ]; do
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Attempt $ATTEMPT/$MAX_ATTEMPTS"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Run intune-portal with all fixes
    env LD_PRELOAD=/usr/lib/libcrypto-332.so:/usr/lib/libssl-332.so \
        GDK_BACKEND=x11 \
        /opt/microsoft/intune/bin/intune-portal

    EXIT_CODE=$?

    # Check exit code
    if [ $EXIT_CODE -eq 0 ]; then
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "✓ SUCCESS! intune-portal completed!"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        echo "Your device should now be enrolled with Intune."
        echo "You can verify by running: intune-portal"
        echo ""
        exit 0
    fi

    # It crashed - show status and retry
    if [ $EXIT_CODE -eq 139 ]; then
        echo "⚠ Crashed with SIGSEGV (exit code 139) - This is the known webkit bug"
    else
        echo "⚠ Exited with code $EXIT_CODE"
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
echo "❌ Maximum attempts ($MAX_ATTEMPTS) reached"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "The issue persists after $MAX_ATTEMPTS attempts."
echo ""
echo "Additional troubleshooting:"
echo "  1. Check logs: sudo journalctl -u microsoft-identity-device-broker.service"
echo "  2. Check logs: journalctl -xe --user"
echo "  3. Try rebooting your system"
echo "  4. Check the README for more solutions"
echo ""
exit 1
