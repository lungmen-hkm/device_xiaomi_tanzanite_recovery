#!/system/bin/sh
# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
#
# Launcher for the stock MTK AIDL boot service.
#
# The service must load the stock vendor libraries first (stock libc++ and
# libbase carry symbols the recovery-built copies lack). Init's global
# LD_LIBRARY_PATH export (system-first, from OrangeFox's init.rc) wins over
# per-service `environment` settings, so set the path here in-process
# before exec instead. This leaves every other service (and the GUI
# binary) on the default search path.

export LD_LIBRARY_PATH=/vendor/lib64:/system/lib64:/vendor/lib64/hw
exec /vendor/bin/hw/android.hardware.boot-service.mtk
