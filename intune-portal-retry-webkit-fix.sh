#!/bin/bash
# Enhanced retry script for intune-portal with WebKit workaround
# Handles the "Cannot register URI scheme oneauth" SIGSEGV bug
# Includes WEBKIT_DISABLE_DMABUF_RENDERER for Wayland compatibility

MAX_ATTEMPTS=50
ATTEMPT=1
DELAY=3

echo "Starting intune-portal retry script (max $MAX_ATTEMPTS attempts)..."
echo "Using WEBKIT_DISABLE_DMABUF_RENDERER=1 for Wayland compatibility"
echo "This will keep retrying due to known webkit2gtk URI scheme bug"
echo ""

while [ $ATTEMPT -le $MAX_ATTEMPTS ]; do
    echo "=== Attempt $ATTEMPT/$MAX_ATTEMPTS ==="

    # Run intune-portal with SSL fix and WebKit workaround
    env LD_PRELOAD=/usr/lib/libcrypto-332.so:/usr/lib/libssl-332.so \
        WEBKIT_DISABLE_DMABUF_RENDERER=1 \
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
echo "Maximum attempts ($MAX_ATTEMPTS) reached. Please check logs:"
echo "  journalctl -xe --user"
echo "  sudo journalctl -u microsoft-identity-device-broker.service"
exit 1
