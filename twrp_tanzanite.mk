#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit some common Omni stuff.
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit from tanzanite device
$(call inherit-product, device/xiaomi/tanzanite/device.mk)

# OrangeFox device variables (KeyMint version, AIDL boot control, flashlight)
$(call inherit-product, device/xiaomi/tanzanite/fox_tanzanite.mk)

PRODUCT_DEVICE := tanzanite
PRODUCT_NAME := twrp_tanzanite
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := tanzanite
PRODUCT_MANUFACTURER := xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="tanzanite-user 12 SP1A.210812.016 OS2.0.210.0.VOGIDXM release-keys"

BUILD_FINGERPRINT := Redmi/tanzanite/tanzanite:12/SP1A.210812.016/OS2.0.210.0.VOGIDXM:user/release-keys
