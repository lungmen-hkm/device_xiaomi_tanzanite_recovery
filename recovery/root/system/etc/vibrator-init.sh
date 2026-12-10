#!/system/bin/sh
# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
#
# MT6789 vibrator haptics setup.
#
# The leds-mtk vibrator only responds to duration/activate after the
# "transient" trigger is selected (stock Android init does the same), and
# selecting it creates the activate/duration sysfs attributes. The vibrator
# device registers asynchronously (deferred probe), so a one-shot write at
# post-fs races registration: when it loses, the trigger stays "none",
# activate/duration never appear, and the GUI falls back to the missing
# timed_output node (no haptics, log spam). Retry until the attributes
# appear instead.

for i in $(seq 1 100); do
    echo transient > /sys/class/leds/vibrator/trigger 2>/dev/null
    [ -e /sys/class/leds/vibrator/activate ] && break
    sleep 0.2
done

chown system:system /sys/class/leds/vibrator/activate 2>/dev/null
chown system:system /sys/class/leds/vibrator/duration 2>/dev/null
chown system:system /sys/class/leds/vibrator/brightness 2>/dev/null
chmod 0664 /sys/class/leds/vibrator/activate 2>/dev/null
chmod 0664 /sys/class/leds/vibrator/duration 2>/dev/null
