#!/system/bin/sh
# TEMPORARY diagnostic wrapper for vendor.boot-default: capture the
# environment and all output when run under init (foreground runs work).
{
    echo "=== boot-service wrap $(date) ==="
    id
    echo "LD_LIBRARY_PATH=$LD_LIBRARY_PATH"
    set
} > /tmp/boot-service.log 2>&1
exec /vendor/bin/hw/android.hardware.boot-service.mtk >>/tmp/boot-service.log 2>&1
