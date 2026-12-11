#!/system/bin/sh
# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
#
# tanzanite_prepdecrypt.sh - make KeyMint see the installed Android's OS
# version and patch levels, then let init start the TEE stack
# (crypto.ready=1). Fail-closed: on any failure crypto.ready is NOT set
# and the TEE stack stays down. Read-only: system/vendor are mounted
# read-only and unmounted again. Nothing is written to /data or
# /metadata.
#
# Why: the stock libkeymint reads ro.build.version.release,
# ro.build.version.security_patch and ro.vendor.build.security_patch to
# configure the TA (TAG_OS_VERSION / TAG_OS_PATCHLEVEL). The MITEE TA
# rejects a key blob whose recorded version/patch is newer than the
# reported values (INVALID_KEY_BLOB) and asks to upgrade an older one;
# an upgrade rewrites the key in a form Android may no longer use.
# Values are therefore taken from the installed ROM's own build.prop
# files (active slot), exactly what KeyMint sees during Android boot.
# Persist must already be mounted (init.recovery.mt6789.rc on fs sets
# vendor.teefs_state=ready) so the TA can read its secure-deletion
# secret and REE-FS store from /mnt/vendor/persist/data.

LOG=/tmp/recovery.log
log() { echo "I:tanzanite_prepdecrypt: $*" >> "$LOG"; }
err() { echo "E:tanzanite_prepdecrypt: $*" >> "$LOG"; }

SUF=$(getprop ro.boot.slot_suffix)
SYS=/tmp/prepdecrypt_system
VEN=/tmp/prepdecrypt_vendor

mount_ro() {
    mkdir -p "$2"
    mount -t erofs -o ro "$1" "$2" 2>/dev/null || \
    mount -t ext4 -o ro,noload "$1" "$2" 2>/dev/null
}

cleanup() {
    umount "$SYS" 2>/dev/null || umount -l "$SYS" 2>/dev/null
    umount "$VEN" 2>/dev/null || umount -l "$VEN" 2>/dev/null
    rmdir "$SYS" "$VEN" 2>/dev/null
}

prop_from() { grep -m1 "^$1=" "$2" 2>/dev/null | cut -d= -f2-; }

log "slot suffix '$SUF'"

# Wait for dm-linear logical partition mapper nodes (created by recovery
# at startup; this script is triggered early via ro.crypto.state).
w=0
while [ "$w" -lt 150 ]; do
    [ -e "/dev/block/mapper/system$SUF" ] && [ -e "/dev/block/mapper/vendor$SUF" ] && break
    sleep 0.2
    w=$((w + 1))
done

if ! mount_ro "/dev/block/mapper/system$SUF" "$SYS"; then
    err "cannot mount system$SUF read-only; TEE stack NOT started"
    cleanup; exit 1
fi
if ! mount_ro "/dev/block/mapper/vendor$SUF" "$VEN"; then
    err "cannot mount vendor$SUF read-only; TEE stack NOT started"
    cleanup; exit 1
fi

SYSPROP="$SYS/system/build.prop"
[ -f "$SYSPROP" ] || SYSPROP="$SYS/build.prop"

REL=$(prop_from ro.build.version.release "$SYSPROP")
SPL=$(prop_from ro.build.version.security_patch "$SYSPROP")
VSPL=$(prop_from ro.vendor.build.security_patch "$VEN/build.prop")
cleanup

log "from build.prop: release='$REL' security_patch='$SPL' vendor_security_patch='$VSPL'"
if [ -z "$REL" ] || [ -z "$SPL" ] || [ -z "$VSPL" ]; then
    err "missing value(s); TEE stack NOT started"
    exit 1
fi

set_prop() {
    resetprop "$1" "$2"
    if [ "$(getprop "$1")" != "$2" ]; then
        err "failed to set $1='$2' (now '$(getprop "$1")'); TEE stack NOT started"
        exit 1
    fi
    log "$1=$2"
}

set_prop ro.build.version.release "$REL"
set_prop ro.build.version.security_patch "$SPL"
set_prop ro.vendor.build.security_patch "$VSPL"

setprop crypto.ready 1
log "crypto.ready=1"
exit 0
