#!/system/bin/sh
# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
#
# Launcher for the stock MTK Gatekeeper AIDL service. See boot-service.sh
# for why the vendor-first library path is set in-process here instead of
# via init service environment.

export LD_LIBRARY_PATH=/vendor/lib64:/system/lib64:/vendor/lib64/hw
export LD_PRELOAD=/system/lib64/libtanzanite_binder_shim.so
exec /vendor/bin/hw/android.hardware.gatekeeper-service.mitee
