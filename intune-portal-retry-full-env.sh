#!/bin/bash
# Enhanced retry script with all possible webkit/wayland workarounds
# Attempts to work around GLib-GObject crashes

MAX_ATTEMPTS=30
ATTEMPT=1
DELAY=4

echo "Starting intune-portal with full environment workarounds..."
echo "This includes:"
echo "  - WEBKIT_DISABLE_DMABUF_RENDERER=1 (Wayland compatibility)"
echo "  - GDK_BACKEND=x11 (Force X11 instead of Wayland)"
echo "  - SSL library preload"
echo ""

while [ $ATTEMPT -le $MAX_ATTEMPTS ]; do
    echo "=== Attempt $ATTEMPT/$MAX_ATTEMPTS ==="

    # Run intune-portal with comprehensive workarounds
    env LD_PRELOAD=/usr/lib/libcrypto-332.so:/usr/lib/libssl-332.so \
        WEBKIT_DISABLE_DMABUF_RENDERER=1 \
        GDK_BACKEND=x11 \
        /opt/microsoft/intune/bin/intune-portal

    EXIT_CODE=$?

    # If it exits cleanly (code 0), we're done
    if [ $EXIT_CODE -eq 0 ]; then
        echo ""
        echo "✓ intune-portal completed successfully!"
        exit 0
    fi

    # If it crashed, wait and retry
    echo "Process exited with code $EXIT_CODE"

    # Check if we should continue
    if [ $ATTEMPT -lt $MAX_ATTEMPTS ]; then
        echo "Waiting ${DELAY}s before retry..."
        sleep $DELAY
        echo ""
    fi

    ATTEMPT=$((ATTEMPT + 1))
done

echo ""
echo "Maximum attempts ($MAX_ATTEMPTS) reached."
echo ""
echo "Next steps:"
echo "  1. Add WEBKIT_DISABLE_DMABUF_RENDERER=1 to /etc/environment:"
echo "     echo 'WEBKIT_DISABLE_DMABUF_RENDERER=1' | sudo tee -a /etc/environment"
echo "  2. Log out and log back in"
echo "  3. Try running intune-portal again"
exit 1
