#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/tanzanite

# Soong modules in this tree (shim/ - see shim/Android.bp).
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# Boot control: no source-built boot HAL is linked here. Recovery gets the
# stock MTK AIDL boot service (android.hardware.boot-service.mtk +
# libmtk_bsg.so) from recovery/root/vendor, which handles both the AOSP
# bootloader control block in /misc and the UFS BootLU selection. The HIDL
# boot services (1.0/1.1/1.2) are pulled into the recovery ramdisk by
# bootable/recovery when AB_OTA_UPDATER=true and are kept as fallback.
# OF_USE_AIDL_BOOT_CONTROL=1 (fox_tanzanite.mk) makes OrangeFox prefer the
# AIDL service through BootControlClient.

# Sideload support. bootable/recovery/prebuilt/Android.mk pulls this into the
# recovery ramdisk when AB_OTA_UPDATER=true, so keep it even though the rest of
# the OTA client stack is not used by recovery.
PRODUCT_PACKAGES += \
    update_engine_sideload

# Copy the stock kernel modules and their load lists into both ramdisks.
# modules.load / modules.load.recovery keep the exact stock load order.
#
# The recovery (rd01) fragment must carry the full module set: when booting
# recovery the MTK bootloader selects only that fragment, and recovery never
# mounts vendor_dlkm. Shipping only the touch stack there left USB, UFS,
# flashlight and haptics unloaded (their modules.load.recovery entries simply
# did not exist). Staging from prebuilt/modules/ via PRODUCT_COPY_FILES keeps
# a single source of truth instead of duplicating ~200 .ko files in
# recovery/root/lib/modules/.
PRODUCT_COPY_FILES += $(foreach file,$(wildcard $(LOCAL_PATH)/prebuilt/modules/*), \
    $(file):$(TARGET_COPY_OUT_VENDOR_RAMDISK)/lib/modules/$(notdir $(file)))
PRODUCT_COPY_FILES += $(foreach file,$(wildcard $(LOCAL_PATH)/prebuilt/modules/*), \
    $(file):$(TARGET_COPY_OUT_RECOVERY)/root/lib/modules/$(notdir $(file)))

# Touch (FocalTech FT3519T) firmware. The driver requests it at probe time, so
# it must exist in whichever ramdisk is running - ship it in both.
PRODUCT_COPY_FILES += $(foreach file,$(wildcard $(LOCAL_PATH)/prebuilt/firmware/*), \
    $(file):$(TARGET_COPY_OUT_VENDOR_RAMDISK)/lib/firmware/$(notdir $(file)))
PRODUCT_COPY_FILES += $(foreach file,$(wildcard $(LOCAL_PATH)/prebuilt/firmware/*), \
    $(file):$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/$(notdir $(file)))

# Force the release-keys build tags for this tree. twrp_tanzanite.mk spoofs
# BUILD_FINGERPRINT as "...:user/release-keys", so these props must match it
# exactly instead of the test-keys the eng build would otherwise emit.
# build/make/core/config.mk also forces BUILD_VERSION_TAGS=release-keys;
# stating the props explicitly here guarantees ro.vendor.build.tags in
# vendor/build.prop even where the optional ?= common prop is dropped.
PRODUCT_SYSTEM_PROPERTIES += \
    ro.build.tags=release-keys \
    ro.system.build.tags=release-keys

PRODUCT_VENDOR_PROPERTIES += \
    ro.vendor.build.tags=release-keys
