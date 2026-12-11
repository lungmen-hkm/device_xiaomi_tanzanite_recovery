#!/bin/sh
#
# Flash the built OrangeFox images to SLOT B ONLY (tanzanite hard rule).
# Every run first switches the active slot to B (`fastboot set_active b`)
# and verifies `current-slot: b` before writing anything. Slot A partitions
# are never written: every fastboot flash target carries an explicit _b
# suffix, and vbmeta is flashed to vbmeta_b only.
#
# Usage (from the OrangeFox builder root, device in bootloader/fastboot):
#   device/xiaomi/tanzanite/flash_b.sh [stock_vbmeta.img]
#
# Images are taken from out/target/product/tanzanite/{boot,vendor_boot}.img
# relative to the builder root (three levels up from this script), or from
# $PWD/out/... when run from the builder root.
#
# vbmeta: pass the stock vbmeta.img from the matching firmware package.
# Without it, vbmeta_b is left untouched and the custom vendor_boot_b may
# fail AVB verification on boot.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BUILD_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../../.." && pwd)
OUT="$BUILD_ROOT/out/target/product/tanzanite"
[ -d "$OUT" ] || OUT="$PWD/out/target/product/tanzanite"

BOOT="$OUT/boot.img"
VENDOR_BOOT="$OUT/vendor_boot.img"
VBMETA="${1:-}"

die() { echo "ERROR: $*" >&2; exit 1; }

command -v fastboot >/dev/null 2>&1 || die "fastboot not found in PATH"
[ -f "$BOOT" ] || die "missing built image: $BOOT (build first: mka bootimage vendorbootimage)"
[ -f "$VENDOR_BOOT" ] || die "missing built image: $VENDOR_BOOT (build first: mka bootimage vendorbootimage)"
if [ -n "$VBMETA" ]; then
    [ -f "$VBMETA" ] || die "vbmeta image not found: $VBMETA"
fi

# Fail closed before touching anything if no device answers. `timeout`
# guards against fastboot waiting forever for a device that is not there.
DEVICES=$(timeout 10 fastboot devices 2>/dev/null || true)
[ -n "$DEVICES" ] || die "no fastboot device found - connect the phone in fastboot mode and retry"

CUR_SLOT_BEFORE=$(timeout 10 fastboot getvar current-slot 2>&1 || true)

echo "fastboot devices:"
echo "$DEVICES"
echo "$CUR_SLOT_BEFORE"

echo "Flashing SLOT B ONLY (active slot will be switched to B first;"
echo "no _a partition will be written):"
echo "  boot_b        <- $BOOT"
echo "  vendor_boot_b <- $VENDOR_BOOT"
[ -n "$VBMETA" ] && echo "  vbmeta_b      <- $VBMETA (verity/verification disabled)"
echo "Press ENTER to switch active slot to B and flash, or CTRL-C to abort ..."
read _answer

# Tanzanite hard rule: switch the active slot to B FIRST, every time, and
# verify it before any partition is written. This only updates the
# bootloader slot metadata; it does not write any slot A partition.
# NOTE: this MTK bootloader latches `current-slot` at session start, so
# getvar still reports the old slot right after set_active; rebooting the
# bootloader is required for the new active slot to be reported.
echo "Switching active slot to B..."
fastboot set_active b

echo "Rebooting bootloader so the new active slot takes effect..."
fastboot reboot bootloader
_attempt=0
while [ "$_attempt" -lt 15 ]; do
    sleep 2
    if [ -n "$(timeout 3 fastboot devices 2>/dev/null || true)" ]; then
        break
    fi
    _attempt=$((_attempt + 1))
done
[ -n "$(timeout 5 fastboot devices 2>/dev/null || true)" ] || die "device did not return to fastboot after reboot bootloader"

CUR_SLOT=$(timeout 10 fastboot getvar current-slot 2>&1 || true)
echo "$CUR_SLOT"
case "$CUR_SLOT" in
  *"current-slot: b"*) ;;
  *) die "active slot is not b after 'set_active b' ($CUR_SLOT) - refusing to flash" ;;
esac
echo "Active slot is B. Flashing _b partitions only..."

fastboot flash boot_b "$BOOT"
fastboot flash vendor_boot_b "$VENDOR_BOOT"
if [ -n "$VBMETA" ]; then
    fastboot --disable-verity --disable-verification flash vbmeta_b "$VBMETA"
else
    echo "NOTE: vbmeta_b not flashed (no stock vbmeta.img argument given)."
fi

echo "Done. Slot A partitions were not touched."
fastboot reboot recovery
echo "Finished!"
