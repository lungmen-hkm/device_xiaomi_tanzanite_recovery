# OrangeFox Recovery device tree — Redmi Note 14 4G (`tanzanite`)

![Status](https://img.shields.io/badge/status-beta-orange)
![Android](https://img.shields.io/badge/Android-16-3DDC84?logo=android&logoColor=white)
![OrangeFox](https://img.shields.io/badge/OrangeFox-R12.1-orange)
![Platform](https://img.shields.io/badge/SoC-MediaTek%20MT6789-blue)
![License](https://img.shields.io/badge/license-Apache--2.0-blue)

Device tree for building **[OrangeFox Recovery](https://orangefox.download/)**
on the Redmi Note 14 4G. It targets an Android 16 base (`fox_16.0`) and the
stock MediaTek GKI 6.12 kernel, with a GKI header v4 `vendor_boot` layout.

> **Status: beta / work in progress.** The recovery boots on slot B from the
> experiment build: touch, USB ADB/MTP, flashlight, sideload and the MTK
> AIDL boot service (slot read path) are verified on hardware. FBE
> decryption is staged but intentionally off (slot B is recovery-only;
> `/data` belongs to slot A). See [Status](#status).

---

## Device specifications

| | |
|---|---|
| Device | Redmi Note 14 4G |
| Codename | `tanzanite` |
| Model | 24117RN76O (global) |
| SoC | MediaTek Helio G99 Ultra (`MT6789`), 6 nm |
| CPU | 2× Cortex-A76 @ 2.2 GHz + 6× Cortex-A55 @ 2.0 GHz |
| GPU | Mali-G57 MC2 |
| RAM | 6 / 8 GB LPDDR4X |
| Storage | 128 / 256 GB UFS 2.2 |
| Display | 6.67″ AMOLED, 1080 × 2400, 120 Hz |
| Battery | 5500 mAh, 33 W |
| Partition scheme | A/B, dynamic partitions (`super`), `vendor_boot` header v4 |
| Kernel | Stock MediaTek GKI 6.12.30 (aarch64) |
| Touch | FocalTech FT3519T |
| Recovery base | OrangeFox R12.1, Android 16 (`fox_16.1`) |

---

## Status

### Working

| Feature | State | Notes |
|---|---|---|
| Boot into recovery | ✅ | Slot B, separate type-2 `recovery` vendor ramdisk fragment |
| Display | ✅ | 1080 × 2400 AMOLED |
| Touch | ✅ | FocalTech FT3519T, loaded from the vendor ramdisk |
| OrangeFox UI | ✅ | R12.1 interface renders and responds |
| Reading A/B slot | ✅ | fstab `slotselect` |

### Known issues / pending on-device verification

| Feature | State | Notes |
|---|---|---|
| ADB / MTP over USB | ✅ tested | Configfs gadget (`musb-hdrc`); ADB shell and MTP both enumerate. |
| Flashlight | ✅ tested | `flashlight.ko`/`flashlights.ko` load; `/tmp/flashlight` brightness bridge works. |
| Haptic feedback | ⛔ disabled by design | `TW_NO_HAPTICS`: the leds-mtk driver ignores the duration OrangeFox writes (measured), so GUI haptics buzz for seconds. Revisit only with a driver-level fix. |
| FBE / metadata `/data` decryption | ⛔ KM4 TA refuses blob | Full degas-proven wiring is in place (persist mounted rw before the TEE stack, prepdecrypt sets ROM version/patchlevels, stock supplicant/KeyMint/keystore2 all running), yet the MITEE KM4 TA still refuses to unwrap the existing metadata blob (`INVALID_KEY_BLOB`, cmd 4) and the supplicant performs no storage reads during the attempt — consistent with a Verified-Boot RoT check inside the KM4 TA (degas KM3.0 accepts after the persist fix; KM4 does not). Backups of `/data` must be taken from the running OS (e.g. rooted), not from recovery. |
| Active-slot switching | ✅ tested (read path) | Stock MTK AIDL boot service runs under init; `bootctl get-active-boot-slot`/`get-suffix` answer correctly. GUI path uses the same BootControlClient. |
| USB OTG sticks | 🔧 software ready | `OF_ENABLE_USB_STORAGE=1`, musb host + role-switch verified (forced host sources VBUS). One tested stick+adapter combo never enumerated — adapter/CC dependent; internal microSD mounts fine. |
| Internal storage (`/data`) | ⏸ by design | `/data` is slot-independent and holds slot A's encrypted Android. It cannot mount until FBE decryption is enabled (see above) — expected, not a bug. Never format it from the experiment slot. |

### Not yet validated

- Flashing ZIP and image files
- Backup / restore (internal storage and OTG)
- UFS edge cases under recovery
- MTP and sideload

The goal is to turn every row above into a tested, documented result before an
official maintainer application. See [docs/TESTING.md](docs/TESTING.md).

---

## AI-assisted development

This device tree was developed end-to-end with an AI coding agent, working from the stock
firmware images, the OrangeFox sources, and public device-tree references. The
human maintainer provided the hardware, the requirements, and the on-device
testing.

The point is deliberate: a complete, buildable recovery device tree for a
recent MediaTek phone can be produced with AI assistance, careful verification
and real hardware testing. The commit history and the documented known issues
are part of that record.

AI-generated changes are reviewed and tested like any other contribution. If
you find a mistake, please open an issue or a merge request.

---

## Contributing

- Keep changes focused and explain the device evidence behind them.
- Do not modify OrangeFox sources or the vendor tree for a device-specific fix;
  keep device changes in this tree.
- Test on hardware and attach `recovery.log` for behaviour changes.
- Follow the [OrangeFox maintainer guidelines](https://wiki.orangefox.tech/dev/maintainers_guidelines).

---

## Credits

See [CREDITS.md](CREDITS.md). Special thanks to the OrangeFox team, TWRP,
SebaUbuntu's device-tree generator, and the public `tanzanite` trees by
[@puuuuh](https://github.com/puuuuh) and
[@gbrsaski20](https://github.com/gbrsaski20).

---

## License

The device-tree configuration and documentation are licensed under the
Apache License 2.0 — see [LICENSE](LICENSE). Prebuilt kernel, modules,
firmware and vendor blobs are proprietary and remain the property of their
owners; see [NOTICE](NOTICE). OrangeFox Recovery itself is GPL-3.0-or-later.
