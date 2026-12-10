#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# OrangeFox device variables for tanzanite. Included from twrp_tanzanite.mk.

# Stock MTK KeyMint (AIDL 4.0) stack version used for FBE metadata decryption.
# OrangeFox asks the keymint service for its version through the VINTF
# manifest; this is the fallback (TW_FORCE_KEYMASTER_VER is set).
OF_DEFAULT_KEYMASTER_VERSION := 4.0

# Slot switching goes through the stock MTK AIDL boot service
# (android.hardware.boot-service.mtk), which updates both the misc
# bootloader control block and the UFS BootLU. bootable/recovery then uses
# BootControlClient instead of the HIDL IBootControl::getService() path.
OF_USE_AIDL_BOOT_CONTROL := 1

# Flashlight. The MT6789 driver exposes a single 0/1 node
# (/sys/devices/platform/flashlights_mt6789/mt6789_flash); init.recovery.mt6789.rc
# bridges it as /tmp/flashlight/brightness with max_brightness = 1, which is
# the file layout OrangeFox expects.
OF_FLASHLIGHT_ENABLE := 1
OF_FL_PATH1 := /tmp/flashlight

# USB storage / OTG mounting. Without this, orangefox.mk sets
# TW_NO_USB_STORAGE and the GUI never mounts USB sticks (/auto0, /auto1).
OF_ENABLE_USB_STORAGE := 1
