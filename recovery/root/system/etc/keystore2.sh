#!/system/bin/sh
# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
#
# Launcher for the stock Android 16 keystore2 shipped at
# /system/bin/keystore2 (see NOTICE). It needs the stock libc++
# (__libcpp_verbose_abort) which init's system-first LD_LIBRARY_PATH
# shadows, so preload it; everything else stays system-first (the tree
# libkeystore2_crypto needs the system BoringSSL, not the vendor one).
# The vendor path is appended for libmisight.so.

export LD_PRELOAD=/vendor/lib64/libc++.so
export LD_LIBRARY_PATH=/system/lib64:/vendor/lib64:/vendor/lib64/hw
exec /system/bin/keystore2 "$@"
