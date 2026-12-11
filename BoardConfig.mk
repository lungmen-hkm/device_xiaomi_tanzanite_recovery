#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/tanzanite

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    vendor \
    odm_dlkm \
    boot \
    vbmeta_vendor \
    product \
    vbmeta_system \
    vendor_dlkm \
    system \
    system_ext

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a55

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

# APEX
DEXPREOPT_GENERATE_APEX_IMAGE := true

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := tanzanite
TARGET_NO_BOOTLOADER := true

# Display
TARGET_SCREEN_DENSITY := 480

# Kernel
BOARD_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_BASE := 0x3fff8000
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
BOARD_KERNEL_PAGESIZE := 4096
BOARD_RAMDISK_OFFSET := 0x26f08000
BOARD_KERNEL_TAGS_OFFSET := 0x07c88000
BOARD_KERNEL_IMAGE_NAME := Image

# Kernel - prebuilt
TARGET_FORCE_PREBUILT_KERNEL := true
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image
TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilt/dtb.img

# Partitions
BOARD_FLASH_BLOCK_SIZE := 262144 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
BOARD_SUPER_PARTITION_SIZE := 9126805504 # TODO: Fix hardcoded value
BOARD_SUPER_PARTITION_GROUPS := xiaomi_dynamic_partitions
BOARD_XIAOMI_DYNAMIC_PARTITIONS_PARTITION_LIST := system system system_ext system_ext vendor vendor product product mi_ext mi_ext vendor_dlkm vendor_dlkm odm_dlkm odm_dlkm
BOARD_XIAOMI_DYNAMIC_PARTITIONS_SIZE := 9122611200 # TODO: Fix hardcoded value

# Platform
TARGET_BOARD_PLATFORM := mt6789

# Recovery
TARGET_RECOVERY_PIXEL_FORMAT := BGRA_8888
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Verified Boot
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

# Security patch levels must match stock: the MITEE TA validates the
# blob upgrade against the HAL-reported OS patch level and rejects
# implausible values (2099 hack gave INVALID_ARGUMENT on upgrade,
# breaking /data metadata decryption).
PLATFORM_SECURITY_PATCH := 2026-09-01
VENDOR_SECURITY_PATCH := 2026-06-05
PLATFORM_VERSION := 16

# TWRP Configuration
TW_THEME := portrait_hdpi
TW_EXTRA_LANGUAGES := true
TW_SCREEN_BLANK_ON_BOOT := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_USE_TOOLBOX := true
TW_INCLUDE_REPACKTOOLS := true

# Backlight: MTK panel reaches 4095 and boots at full blast (flashbang).
# Default to ~10% at GUI start.
TW_MAX_BRIGHTNESS := 4095
TW_DEFAULT_BRIGHTNESS := 410

# GUI haptics on MT6789: regulator-vibrator exposes LED-class
# brightness only (no activate/duration attrs, no timed_output), so
# minuitwrp vibrate() pulses brightness with a userspace timer for the
# requested duration (see minuitwrp/events.cpp). Verified on device
# (max_brightness=255, manual 300ms pulse) 2026-12-11.
TW_NO_HAPTICS := false

# Battery: GUI monitor reads sysfs directly (legacy path). The
# health@2.1 HAL is intentionally not started in recovery (not declared
# in the VINTF device manifest; it SIGABRTs on registration), so the
# HAL-based GetBatteryInfo path has no provider. The stock 6.12
# kernel's battery/capacity agrees with bms/capacity and rtc_ui_soc
# on device (79 = 79 = 79), so no battfixd OCV daemon is needed.
TW_USE_LEGACY_BATTERY_SERVICES := true

# TWRP crypto / FBE support.
# TW_INCLUDE_CRYPTO enables the TWRP crypto framework (fscrypt/vold) and
# auto-enables TW_INCLUDE_CRYPTO_FBE + -DTW_INCLUDE_FBE and
# -DTW_INCLUDE_FBE_METADATA_DECRYPT (see bootable/recovery/Android.mk), which
# is what /data on this device needs: it is FBE with a metadata partition.
# Decryption talks to the stock MTK services shipped under recovery/root
# (tee-supplicant, KeyMint 4.0 AIDL, Gatekeeper AIDL; see init.mitee.rc).
# NOTE: crypto is ON. Slot B is recovery-only (no Android installed on B),
# so /data belongs to slot A; decryption testing against it was explicitly
# sanctioned by the maintainer. Do not format /data from this slot.
TW_INCLUDE_CRYPTO := true
TW_FORCE_KEYMASTER_VER := true
BOARD_USES_METADATA_PARTITION := true
TW_USE_FSCRYPT_POLICY := 2

# --- A17 crypto (adapted from gbrsaski20/twrp_tanzanite a17/boardconfig-a17.mk) ---
# Explicit forms of the flags TW_INCLUDE_CRYPTO auto-enables above, stated
# explicitly as in that patch set. TW_LOAD_VENDOR_BOOT_MODULES from that
# file is deliberately NOT taken: it is a no-op without
# TW_LOAD_VENDOR_MODULES, and our module loading (stock modules staged
# into both ramdisks + modules.load.recovery) is proven working.
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true

# Libraries the crypto-enabled recovery binary needs in the ramdisk but the
# stock relink list does not carry:
# - libsysutils.so: DT_NEEDED by /system/bin/recovery once crypto is on
#   (kept even with crypto currently off so re-enabling it is a flag flip).
# - libcap.so: DT_NEEDED by logd.
TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libsysutils.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libcap.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libtanzanite_binder_shim.so

# Logging tools in the ramdisk so recovery logs can actually be captured
# (logd/logcat were missing entirely - maintainer test logs need them).
TW_RECOVERY_ADDITIONAL_RELINK_BINARY_FILES += \
    $(TARGET_OUT_EXECUTABLES)/logcat \
    $(TARGET_OUT_EXECUTABLES)/logd

# USB: ship our own configfs init.recovery.usb.rc (recovery/root/) instead of
# the OrangeFox legacy /sys/class/android_usb one, which does not exist on
# this 6.12 GKI kernel. bootable/recovery/etc/Android.mk honours this flag.
TW_EXCLUDE_DEFAULT_USB_INIT := true

# OrangeFox R12
FOX_AB_DEVICE := 1
OF_MAINTAINER := lungmenhkm
FOX_MAINTAINER_PATCH_VERSION := 1

# Vendor Boot (GKI header v4)
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
# Keep the recovery ramdisk as its own type-2 vendor_ramdisk fragment named
# "recovery". The MTK bootloader selects that fragment when booting recovery
# (fastboot reboot recovery / misc boot-recovery). Merging it into the
# platform ramdisk removes the fragment and the device falls through to a
# normal boot instead - which is why the single-rd00 builds never entered
# recovery. This matches the stock vendor_boot fragment layout.
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_RAMDISK_USE_LZ4 := true

# Match the stock vendor_boot bootconfig (94 bytes). Setting BOARD_BOOTCONFIG
# also appends "bootconfig" to the vendor cmdline, exactly like the stock image.
BOARD_BOOTCONFIG := \
    kernel.rcu_nocbs=all \
    kernel.rcutree.enable_rcu_lazy=1 \
    kernel.rcupdate.rcu_cpu_stall_cputime=1

# mkbootimg arguments
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb $(TARGET_PREBUILT_DTB)
# The stock vendor_boot loads the DTB at the tags address (0x47c80000).
# mkbootimg's default dtb_offset (0x01f00000) would place it at 0x41ef8000,
# which overlaps the decompressed kernel Image (0x40000000..~0x42280000) and
# causes an early boot panic / blackscreen.
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_KERNEL_TAGS_OFFSET)

# Soong ELF validation: allow the prebuilt vendor kernel modules
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
# Android 16 enforces 16KB page alignment on prebuilt ELFs; the bundled
# magiskboot prebuilt is 4KB-aligned and fails check_elf_files.
BUILD_BROKEN_PREBUILT_ELF_FILES := true
