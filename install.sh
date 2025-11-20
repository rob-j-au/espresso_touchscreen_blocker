#!/bin/bash

# USB Device Blocker Installation Script
# This script installs the USB blocker as a system daemon

set -e  # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DAEMON_SCRIPT="$SCRIPT_DIR/block_touchsc.sh"
PLIST_FILE="$SCRIPT_DIR/com.espresso_touchscreen.blocker.plist"
DAEMON_DEST="/Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist"

echo "=== USB Device Blocker Installation ==="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Error: This script must be run as root (use sudo)"
    exit 1
fi

# Check if files exist
if [ ! -f "$DAEMON_SCRIPT" ]; then
    echo "Error: block_touchsc.sh not found in $SCRIPT_DIR"
    exit 1
fi

if [ ! -f "$PLIST_FILE" ]; then
    echo "Error: com.espresso_touchscreen.blocker.plist not found in $SCRIPT_DIR"
    exit 1
fi

echo "Step 1: Making script executable..."
chmod +x "$DAEMON_SCRIPT"
echo "✓ Script is now executable"
echo ""

echo "Step 2: Updating plist with current paths and copying to LaunchDaemons..."
# Create a temporary plist with updated paths
TEMP_PLIST="/tmp/com.espresso_touchscreen.blocker.plist.tmp"
sed "s|INSTALL_DIR|$SCRIPT_DIR|g" "$PLIST_FILE" > "$TEMP_PLIST"
cp "$TEMP_PLIST" "$DAEMON_DEST"
rm "$TEMP_PLIST"
echo "✓ Plist updated with path: $SCRIPT_DIR"
echo "✓ Plist copied to $DAEMON_DEST"
echo ""

echo "Step 3: Setting proper permissions..."
chown root:wheel "$DAEMON_DEST"
chmod 644 "$DAEMON_DEST"
echo "✓ Permissions set"
echo ""

echo "Step 4: Loading the daemon..."
# Try modern command first, fall back to legacy if needed
if launchctl bootstrap system "$DAEMON_DEST" 2>/dev/null; then
    echo "✓ Daemon loaded successfully (using bootstrap)"
elif launchctl load "$DAEMON_DEST" 2>/dev/null; then
    echo "✓ Daemon loaded successfully (using load)"
else
    echo "⚠ Warning: Failed to load daemon automatically"
    echo "  Try manually: sudo launchctl bootstrap system $DAEMON_DEST"
    exit 1
fi
echo ""

echo "Step 5: Verifying installation..."
sleep 2
if launchctl list | grep -q "com.espresso_touchscreen.blocker"; then
    echo "✓ Daemon is running"
else
    echo "⚠ Warning: Daemon may not be running"
    echo "  Check with: sudo launchctl list | grep com.espresso_touchscreen.blocker"
fi
echo ""

echo "=== Installation Complete ==="
echo ""
echo "The USB blocker is now running as a system daemon."
echo "It will automatically start on boot."
echo ""
echo "Useful commands:"
echo "  View logs:        tail -f /tmp/espresso_touchscreen_blocker.log"
echo "  Check status:     sudo launchctl list | grep com.espresso_touchscreen.blocker"
echo "  Stop daemon:      sudo launchctl bootout system $DAEMON_DEST"
echo "  Start daemon:     sudo launchctl bootstrap system $DAEMON_DEST"
echo ""
