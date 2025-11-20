#!/bin/bash

# USB Device Blocker for TouchSc (WingCool Inc.)
# Vendor ID: 1386 (0x056a), Product ID: 1321 (0x0529)

VENDOR_ID="1386"
PRODUCT_ID="1321"
LOG_FILE="/tmp/espresso_touchscreen_blocker.log"

echo "$(date): USB blocker started" >> "$LOG_FILE"

while true; do
    # Check if device is connected
    if ioreg -p IOUSB -w0 -l | grep -B 30 "idVendor.*$VENDOR_ID" | grep -q "idProduct.*$PRODUCT_ID"; then
        echo "$(date): TouchSc device detected" >> "$LOG_FILE"
        
        # Disable the device as an input device using hidutil
        # This prevents it from functioning as a trackpad
        # Running this repeatedly is harmless and ensures device stays disabled
        hidutil property --matching '{"VendorID":1386,"ProductID":1321}' --set '{"UserDeviceUsagePairs":[]}' > /dev/null 2>&1
        
        # Wait before checking again to avoid spam
        sleep 5
    fi
    
    sleep 30
done
