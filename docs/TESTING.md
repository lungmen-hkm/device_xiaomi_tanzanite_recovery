# Testing checklist

This checklist mirrors the OrangeFox maintainer test suite. For every release,
run each item on the **exact build being released** and archive a separate
recovery log. A maintainer application is rejected if the logs are missing.

## Preparation

```bash
# Boot the recovery, then:
adb devices
adb shell getprop ro.hardware
adb shell getprop sys.usb.configfs
adb shell ls /sys/class/udc
adb pull /tmp/recovery.log
adb pull /tmp/logcat.log
```

Record the build fingerprint and `FOX_MAINTAINER_PATCH_VERSION` in the release
notes.

## Basic functionality

- [ ] Boot into recovery
- [ ] Touch input
- [ ] Install a ZIP
- [ ] Install an image (`.img`)
- [ ] Backup to internal storage
- [ ] Restore from internal storage
- [ ] Read the external SD card / OTG (if present)
- [ ] Backup to external SD card / OTG
- [ ] MIUI/HyperOS OTA (if applicable)
- [ ] Built-in features open and behave normally
- [ ] Settings survive a reboot
- [ ] Decrypt `/data` with no lockscreen password set
- [ ] Decrypt `/data` with a lockscreen password set

## Advanced functionality

- [ ] Recovery password protection
- [ ] Flashlight
- [ ] Theme change survives a reboot
- [ ] Splash change survives a reboot
- [ ] Change the active slot (A/B)
- [ ] MTP
- [ ] ADB sideload

## Log naming

Use one file per operation, for example:

```
logs/01-boot.log
logs/02-touch.log
logs/03-install-zip.log
logs/04-install-img.log
logs/05-backup-internal.log
logs/06-restore-internal.log
logs/07-otg.log
logs/08-settings.log
logs/09-decrypt-nopin.log
logs/10-decrypt-pin.log
logs/11-flashlight.log
logs/12-theme.log
logs/13-slot-switch.log
```

## Items implemented but awaiting on-device verification

- USB ADB/MTP enumeration (configfs gadget, `musb-hdrc` controller)
- Flashlight toggle
- Slot switching via the MTK AIDL boot service — verify the UFS BootLU
  actually changes and the device boots the newly selected slot. Slot B
  only: never flash or switch to A during bring-up testing.

## Known limitation: /data decryption is blocked by the KM4 TA

The full crypto chain runs in recovery (tee-supplicant, stock KeyMint 4.0
and Gatekeeper AIDL services, stock Android 16 keystore2 — all verified
running under init, `Some(400)` accepted), with the degas/duchamp-proven
ordering: persist mounted rw at `on fs`, prepdecrypt sets version/
patchlevels from the installed ROM, then supplicant → KeyMint →
(delayed) Gatekeeper. Nevertheless the MITEE KM4 TA refuses to unwrap
the existing metadata key blob with `INVALID_KEY_BLOB` (cmd 4), and the
supplicant performs no storage file reads during the attempt —
consistent with a Verified-Boot Root-of-Trust check inside the KM4 TA
latched by the bootloader for the booted image. (The KM3.0 TA on degas
accepts after the same persist fix; KM4 does not. The thor OS-version
fix and patchlevel alignment were also ruled out on-device.) Document
it in every release; take `/data` backups from the running (rooted) OS
instead. Never format `/data` or erase `metadata` expecting recovery
to restore access.
