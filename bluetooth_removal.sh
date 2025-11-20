#!/bin/bash

# Bluetooth Device Removal Script for Espresso Touchscreen
# This script manually removes "Magic Trackpad 2" Bluetooth devices
# that are created by the broken Espresso touchscreen hardware

echo "=== Espresso Touchscreen Bluetooth Removal ==="
echo ""

# Check if blueutil is installed
BLUEUTIL="/opt/homebrew/bin/blueutil"
if [ ! -f "$BLUEUTIL" ]; then
    echo "Error: blueutil is not installed"
    echo "Install it with: brew install blueutil"
    exit 1
fi

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    echo "Warning: This script should NOT be run as root (don't use sudo)"
    echo "Bluetooth operations need to run as your user account, not root"
    exit 1
fi

echo "Searching for 'Magic Trackpad 2' Bluetooth devices..."
echo ""

# Find all Magic Trackpad 2 devices
BT_DEVICES=$(env BLUEUTIL_ALLOW_ROOT=1 "$BLUEUTIL" --paired 2>/dev/null | grep -i "magic trackpad 2")

if [ -z "$BT_DEVICES" ]; then
    echo "✓ No 'Magic Trackpad 2' devices found"
    echo ""
    exit 0
fi

echo "Found the following devices:"
echo "$BT_DEVICES"
echo ""

# Extract addresses
BT_ADDRS=$(echo "$BT_DEVICES" | grep -oE "[0-9a-f]{2}-[0-9a-f]{2}-[0-9a-f]{2}-[0-9a-f]{2}-[0-9a-f]{2}-[0-9a-f]{2}")

if [ -z "$BT_ADDRS" ]; then
    echo "Error: Could not extract Bluetooth addresses"
    exit 1
fi

# Confirm with user
echo "This will unpair the following Bluetooth addresses:"
echo "$BT_ADDRS"
echo ""
read -p "Continue? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled"
    exit 0
fi

echo ""
echo "Removing devices..."

# Unpair each device
echo "$BT_ADDRS" | while read -r BT_ADDR; do
    if [ ! -z "$BT_ADDR" ]; then
        echo "  Disconnecting $BT_ADDR..."
        env BLUEUTIL_ALLOW_ROOT=1 "$BLUEUTIL" --disconnect "$BT_ADDR" 2>/dev/null || true
        
        echo "  Unpairing $BT_ADDR..."
        env BLUEUTIL_ALLOW_ROOT=1 "$BLUEUTIL" --unpair "$BT_ADDR" 2>/dev/null || true
        
        echo "  ✓ Removed $BT_ADDR"
    fi
done

echo ""
echo "=== Removal Complete ==="
echo ""
echo "Note: The fake 'Magic Trackpad 2' may reappear when you replug"
echo "the Espresso display. The main daemon will prevent it from"
echo "functioning as an input device, but you can run this script"
echo "again to clean up the Bluetooth device list."
echo ""
