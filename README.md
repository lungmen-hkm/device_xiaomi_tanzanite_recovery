# OrangeFox Recovery device tree — Redmi Note 14 4G (`tanzanite`)

![Status](https://img.shields.io/badge/status-beta-orange)
![Android](https://img.shields.io/badge/Android-16-3DDC84?logo=android&logoColor=white)
![OrangeFox](https://img.shields.io/badge/OrangeFox-R12.1-orange)
![Platform](https://img.shields.io/badge/SoC-MediaTek%20MT6789-blue)
![License](https://img.shields.io/badge/license-Apache--2.0-blue)

Device tree for building **[OrangeFox Recovery](https://orangefox.download/)**
on the Redmi Note 14 4G. It targets an Android 16 base (`fox_14.1`) and the
stock MediaTek GKI 6.12 kernel, with a GKI header v4 `vendor_boot` layout.

> **Status: beta / work in progress.** The recovery boots on slot B from the
> experiment build: touch, USB ADB/MTP, flashlight, sideload and the MTK
> AIDL boot service (slot read path) are verified on hardware. FBE
> decryption is staged but intentionally off (slot B is recovery-only;
> `/data` belongs to slot A).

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
| Recovery base | OrangeFox R12.1, Android 16 (`fox_14.1`) |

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

## License

The device-tree configuration and documentation are licensed under the
Apache License 2.0, see [LICENSE](LICENSE). Prebuilt kernel, modules,
firmware and vendor blobs are proprietary and remain the property of their
owners; see [NOTICE](NOTICE). OrangeFox Recovery itself is GPL-3.0-or-later.
