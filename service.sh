#!/system/bin/sh
# LSPosed Preint Bridge - Service Script
# This script runs at boot to bridge LSPosed to Magisk preint

# Wait for system to be fully booted
sleep 30

# Device-specific configurations
PREINT_DEVICE="/dev/block/sdc13"
PREINT_MOUNT="/dev/fzrpakgdezuqkjw/.magisk/preint"
LSPOSED_MODULE_DIR="/data/adb/modules/zygisk_lsposed"
LSPOSED_PREINT_DIR="$PREINT_MOUNT/zygisk_lsposed"

# Log function
log_msg() {
    echo "LSPosedPreintBridge: $1"
    log -t LSPosedPreintBridge "$1"
}

log_msg "Starting LSPosed Preint Bridge..."

# Step 1: Create preint directory structure
log_msg "Creating preint directory structure..."
mkdir -p "$PREINT_MOUNT" 2>/dev/null

# Step 2: Mount preint device
log_msg "Mounting preint device $PREINT_DEVICE to $PREINT_MOUNT..."
if ! mount | grep -q "$PREINT_MOUNT"; then
    mount "$PREINT_DEVICE" "$PREINT_MOUNT" 2>/dev/null
    if [ $? -eq 0 ]; then
        log_msg "Preint mount successful"
    else
        log_msg "Preint mount failed"
        exit 1
    fi
else
    log_msg "Preint already mounted"
fi

# Step 3: Create LSPosed directory in preint
log_msg "Creating LSPosed directory in preint..."
mkdir -p "$LSPOSED_PREINT_DIR" 2>/dev/null

# Step 4: Copy LSPosed sepolicy.rule if available
if [ -f "$LSPOSED_MODULE_DIR/sepolicy.rule" ]; then
    log_msg "Copying LSPosed sepolicy.rule to preint..."
    cp "$LSPOSED_MODULE_DIR/sepolicy.rule" "$LSPOSED_PREINT_DIR/sepolicy.rule"
    log_msg "LSPosed policy staged successfully"
else
    log_msg "LSPosed sepolicy.rule not found at $LSPOSED_MODULE_DIR/sepolicy.rule"
fi

# Step 5: Apply SELinux permissions
log_msg "Applying SELinux permissions..."

# File execute permission
magiskpolicy --live "allow dex2oat dex2oat_exec file execute_no_trans" 2>/dev/null

# Process transition permission (critical and often missed)
magiskpolicy --live "allow installd dex2oat process2 nosuid_transition" 2>/dev/null

log_msg "SELinux permissions applied"

# Step 6: Verify setup
if mount | grep -q "$PREINT_MOUNT"; then
    log_msg "LSPosed Preint Bridge setup completed successfully"
else
    log_msg "LSPosed Preint Bridge setup failed - preint not mounted"
    exit 1
fi

log_msg "LSPosed Preint Bridge initialization complete"
