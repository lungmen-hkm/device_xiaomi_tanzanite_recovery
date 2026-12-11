#!/system/bin/sh
# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
#
# Launcher for the stock MITEE tee-supplicant. Vendor libraries must
# resolve first (stock libteecli/libc++): init's global LD_LIBRARY_PATH
# export overrides per-service environment on this build, so set it in
# process before exec (same pattern as boot-service.sh).

export LD_LIBRARY_PATH=/vendor/lib64:/system/lib64
exec /vendor/bin/tee-supplicant
