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
#
# Root of Trust: stock libkeymint.so also reads ro.boot.vbmeta.digest
# and ro.boot.vbmeta.device_state to build the RoT it passes to the TA
# (strings in libkeymint.so). Recovery init does not set either prop
# (absent in the recovery prop dump), and slot B's vbmeta was rewritten
# by fastboot --disable-verity, so the TA saw an empty/wrong digest
# versus the stock slot A value the metadata blob was created under
# (INVALID_KEY_BLOB even with every other check passing; the degas
# MiTEE research reached the same -33 from a missing-TA-storage cause,
# which does not apply here - supplicant runs and opens dirf.db).
# Feed the stock Android values captured on OS3.0.305.0.WOGMIXM slot A
# (`adb shell getprop ro.boot.vbmeta.digest` /
#  `.device_state` in Android; recapture after a firmware update that
# changes vbmeta).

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

# RoT binding (see header): stock slot A values for OS3.0.305.0.WOGMIXM.
set_prop ro.boot.vbmeta.digest aa7fc90e36ac35713b5e3ca124d13129c1f190ac6bb1349a7ad36fa9b6f9cc03
set_prop ro.boot.vbmeta.device_state unlocked

setprop crypto.ready 1
log "crypto.ready=1"
exit 0
