#!/bin/bash
echo "Retrying intune-portal until it succeeds..."
until env LD_PRELOAD=/usr/lib/libcrypto-332.so:/usr/lib/libssl-332.so /opt/microsoft/intune/bin/intune-portal; do
    echo "Crashed, retrying in 2 seconds..."
    sleep 2
done
