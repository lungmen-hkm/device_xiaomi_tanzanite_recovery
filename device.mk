#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/tanzanite

# Boot control HAL (A/B slot control)
PRODUCT_PACKAGES += \
    android.hardware.boot@1.0-impl \
    android.hardware.boot@1.0-service \
    bootctrl.mt6789

# Sideload support. bootable/recovery/prebuilt/Android.mk pulls this into the
# recovery ramdisk when AB_OTA_UPDATER=true, so keep it even though the rest of
# the OTA client stack is not used by recovery.
PRODUCT_PACKAGES += \
    update_engine_sideload

# Copy the stock kernel modules and their load lists into the vendor ramdisk.
# modules.load / modules.load.recovery keep the exact stock load order.
PRODUCT_COPY_FILES += $(foreach file,$(wildcard $(LOCAL_PATH)/prebuilt/modules/*), \
    $(file):$(TARGET_COPY_OUT_VENDOR_RAMDISK)/lib/modules/$(notdir $(file)))

# Touch (FocalTech FT3519T) is a second-stage vendor_dlkm module in normal
# Android: init.touch.rc modprobes it after /vendor_dlkm is mounted. Recovery
# never mounts vendor_dlkm, so ship the module stack + firmware in the vendor
# ramdisk and load it from modules.load.recovery at first stage instead.
PRODUCT_COPY_FILES += $(foreach file,$(wildcard $(LOCAL_PATH)/prebuilt/firmware/*), \
    $(file):$(TARGET_COPY_OUT_VENDOR_RAMDISK)/lib/firmware/$(notdir $(file)))
