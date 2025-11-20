# USB Device Blocker for TouchSc

A macOS daemon that automatically detects and blocks specific USB devices (TouchSc by WingCool Inc.) from functioning on your system.

## Fix for Broken Espresso Touchscreen

The Espresso touchscreen device (manufactured by WingCool Inc.) has a critical firmware flaw where it masquerades as an Apple Magic Trackpad 2 when connected via USB. This causes several issues:

- **Device spoofing**: The device reports Apple's Vendor ID (1452) and Magic Trackpad Product ID (613) over Bluetooth while using its actual IDs (VID: 1386, PID: 1321) over USB
- **Unintended input**: The device registers as a HID input device, causing phantom trackpad events that interfere with normal system operation
- **Bluetooth pairing pollution**: The fake "Magic Trackpad 2" automatically pairs and clutters the Bluetooth device list
- **Driver confusion**: macOS loads trackpad drivers for a device that isn't actually a trackpad, leading to unexpected behavior
- **Persists after software removal**: Even after uninstalling the Espresso Flow software, the touchscreen hardware continues to register as an input device, making the display unusable without the companion software

This tool solves the problem by monitoring for the device's actual USB identifiers and disabling its HID functionality, preventing it from registering as an input device while still allowing other USB functions to work. This is particularly useful if you've removed Espresso Flow but still want to use the display for video output without the broken touch input interfering with your system.

## Overview

This tool monitors USB connections and automatically disables the TouchSc device (Vendor ID: 1386, Product ID: 1321) when detected. It runs as a background service using macOS's `launchd` system.

## Files

- `block_touchsc.sh` - Main monitoring script that detects and blocks the USB device
- `com.espresso_touchscreen.blocker.plist` - LaunchDaemon configuration file for automatic startup
- `install.sh` - Installation script
- `bluetooth_removal.sh` - Manual script to remove fake "Magic Trackpad 2" Bluetooth devices
- Logs are written to `/tmp/espresso_touchscreen_blocker.log`, `/tmp/espresso_touchscreen_blocker_stdout.log`, and `/tmp/espresso_touchscreen_blocker_stderr.log`

## Installation

Run the installation script:

```bash
sudo ./install.sh
```

The script will automatically:
- Make the blocker script executable
- Update paths in the configuration file
- Copy files to the system directory
- Set proper permissions
- Start the daemon

## Usage

Once installed, the blocker runs automatically in the background. It will:

1. **Monitor** USB connections every 30 seconds
2. **Detect** when the TouchSc device is connected
3. **Disable** the device's HID (trackpad) functionality to prevent input
4. **Notify** you via macOS notification when a blocked device is detected
5. **Log** all activity to `/tmp/espresso_touchscreen_blocker.log`

**Note:** The device may still appear in Bluetooth settings as "Magic Trackpad 2" but its input functionality is disabled and it cannot be used as a trackpad.

### Bluetooth Device Removal

The daemon cannot automatically remove the fake "Magic Trackpad 2" from your Bluetooth device list due to macOS security restrictions. System daemons (LaunchDaemons) run as root and cannot access user-level Bluetooth devices - this is a security feature of macOS that prevents system services from manipulating user Bluetooth settings.

To manually remove the fake Bluetooth device, run:

```bash
./bluetooth_removal.sh
```

**Important:** Do NOT run this script with `sudo`. It must run as your user account to access Bluetooth settings.

This script will:
- Find all "Magic Trackpad 2" devices in your Bluetooth settings
- Disconnect and unpair them
- Require [blueutil](https://github.com/toy/blueutil) to be installed (`brew install blueutil`)

The fake device may reappear when you replug the display, but the main daemon will prevent it from functioning as an input device. You can run the Bluetooth removal script again anytime to clean up your device list.

## Management Commands

### Check if the daemon is running

```bash
sudo launchctl list | grep com.espresso_touchscreen.blocker
```

### Stop the daemon

```bash
sudo launchctl bootout system /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
```

Or for older macOS versions:

```bash
sudo launchctl unload /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
```

### Start the daemon

```bash
sudo launchctl bootstrap system /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
```

Or for older macOS versions:

```bash
sudo launchctl load /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
```

### Restart the daemon

```bash
sudo launchctl bootout system /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
```

### View logs

```bash
# Main blocker log
tail -f /tmp/espresso_touchscreen_blocker.log

# Standard output
tail -f /tmp/espresso_touchscreen_blocker_stdout.log

# Error output
tail -f /tmp/espresso_touchscreen_blocker_stderr.log
```

## Uninstallation

### 1. Unload the daemon

```bash
sudo launchctl bootout system /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
```

Or for older macOS versions:

```bash
sudo launchctl unload /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
```

### 2. Remove the plist file

```bash
sudo rm /Library/LaunchDaemons/com.espresso_touchscreen.blocker.plist
```

### 3. (Optional) Remove log files

```bash
rm /tmp/espresso_touchscreen_blocker*.log
```

## Customization

To block a different USB device, edit `block_touchsc.sh` and change:

- `VENDOR_ID` - The USB vendor ID (decimal format)
- `PRODUCT_ID` - The USB product ID (decimal format)

You can find these IDs by running:

```bash
system_profiler SPUSBDataType
```

## Requirements

- macOS (tested on modern versions)
- Root/sudo access for installation
- `ioreg`, `pkill`, and `osascript` commands (included with macOS)

## Notes

- The daemon runs with `KeepAlive` enabled, so it will automatically restart if it crashes
- The script checks for devices every 2 seconds by default
- Notifications require the terminal or script to have notification permissions
- Full device unbinding requires kernel-level access and may not be fully implemented

## Troubleshooting

**Daemon not starting:**
- Check permissions on the plist file
- Verify the script path in `com.usb.blocker.plist` is correct
- Check error logs: `cat /tmp/usb_blocker_stderr.log`

**Device not being blocked:**
- Verify the vendor and product IDs are correct
- Check if the script has proper permissions
- Review the log file for detection messages

**Notifications not appearing:**
- Grant notification permissions to Terminal or the parent process
- Check System Preferences > Notifications

## License

This is a utility script for personal use.
