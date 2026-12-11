#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

# OrangeFox build variables. `source build/envsetup.sh` picks this file up.
# Keep FOX_/OF_ build variables here (or export them manually) — not in
# BoardConfig.mk.
export FOX_BUILD_DEVICE=tanzanite
export FOX_AB_DEVICE=1
export OF_MAINTAINER=lungmenhkm
export FOX_MAINTAINER_PATCH_VERSION=1

# lunch combos
add_lunch_combo twrp_tanzanite-user
add_lunch_combo twrp_tanzanite-userdebug
add_lunch_combo twrp_tanzanite-eng
