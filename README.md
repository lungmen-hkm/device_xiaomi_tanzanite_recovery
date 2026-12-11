# OrangeFox Recovery device tree — Redmi Note 14 4G (`tanzanite`)

![Status](https://img.shields.io/badge/status-beta-orange)
![Android](https://img.shields.io/badge/Android-14-3DDC84?logo=android&logoColor=white)
![OrangeFox](https://img.shields.io/badge/OrangeFox-R12.1-orange)
![Platform](https://img.shields.io/badge/SoC-MediaTek%20MT6789-blue)
![License](https://img.shields.io/badge/license-Apache--2.0-blue)

Device tree for building **[OrangeFox Recovery](https://orangefox.download/)**
on the Redmi Note 14 4G. It targets an Android 14 base (`fox_14.1`) and the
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
| Recovery base | OrangeFox R12.1, Android 14 (`fox_14.1`) |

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

## Repository layout

```
.
├── Android.bp / Android.mk        # Soong/Make glue
├── AndroidProducts.mk             # lunch combos
├── BoardConfig.mk                 # board, kernel, partition and recovery flags
├── device.mk                      # packages, module/firmware copy rules
├── fox_tanzanite.mk               # OrangeFox device variables
├── twrp_tanzanite.mk              # product definition
├── vendorsetup.sh                 # OrangeFox build variables
├── recovery.fstab                 # stock-derived fstab
├── recovery/root/                 # recovery ramdisk overlay
│   ├── init.recovery.mt6789.rc    # MT6789 platform init (persist, haptics, flashlight, boot service)
│   ├── init.recovery.usb.rc       # configfs USB gadget (musb-hdrc)
│   ├── init.mitee.rc              # TEE / KeyMint / Gatekeeper service wiring
│   ├── system/etc/persist.fstab   # persist partition mount for the TEE
│   ├── system/etc/vintf/          # KeyMint / Gatekeeper / boot manifests
│   └── vendor/                    # Mitee, KeyMint, Gatekeeper, TEE and boot-control blobs
└── prebuilt/
    ├── Image                      # stock GKI 6.12.30 kernel
    ├── dtb.img                    # stock DTB
    ├── modules/                   # 208 stock kernel modules + load lists (staged into both ramdisks)
    └── firmware/                  # FT3519T touch firmware
```

---

## Requirements

- A Linux build host (Ubuntu 22.04/24.04 recommended).
- At least 16 GB RAM and ~100 GB of free disk space for `fox_14.1`.
- Python 2/3 as required by the OrangeFox 14.1 build system, `git`, `repo`,
  `ccache` (optional), and the usual AOSP build dependencies.
- The device, unlocked bootloader, and `adb`/`fastboot` for testing.

The official prerequisites are maintained on the
[OrangeFox wiki](https://wiki.orangefox.tech/dev/building).

---

## Building

### 1. Sync the OrangeFox 14.1 sources

```bash
mkdir -p ~/OrangeFox_sync
cd ~/OrangeFox_sync
git clone https://gitlab.com/OrangeFox/sync.git
cd sync
./orangefox_sync.sh --branch 14.1 --path ~/fox_14.1
```

### 2. Clone this tree into the source checkout

```bash
cd ~/fox_14.1
git clone https://gitlab.com/<your-namespace>/device_xiaomi_tanzanite.git \
    -b fox_14.1 device/xiaomi/tanzanite
```

### 3. Build

```bash
cd ~/fox_14.1
export FOX_BUILD_DEVICE=tanzanite
export FOX_AB_DEVICE=1
source build/envsetup.sh
lunch twrp_tanzanite-bp2a-eng
mka recoveryimage -j$(nproc)
```

For manual flashing of this GKI v4 device, the explicit targets are:

```bash
mka bootimage vendorbootimage -j$(nproc)
```

Outputs land in `out/target/product/tanzanite/`. The OrangeFox ZIP/image is
named `OrangeFox-*-tanzanite.*`; the raw images are `boot.img` and
`vendor_boot.img`.

### Build notes

- Keep `prebuilt/Image` (stock 6.12.30) — the stock `.ko` modules do not load
  on a 6.18 GKI kernel.
- `BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT` and
  `BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT` must stay enabled. The MTK
  bootloader needs the separate type-2 `recovery` vendor ramdisk fragment;
  merging it into the platform ramdisk causes a bootloop / normal boot.
- The vendor ramdisk must stay below the 64 MiB `vendor_boot` limit
  (`67108864` bytes).
- If `mka` says there is no work to do after a ramdisk change, delete
  `vendor_boot.img`, `ramdisk-recovery.img`,
  `obj/PACKAGING/vendor_ramdisk_fragments_intermediates` and
  `ramdisk_files-timestamp`, then rebuild.

---

## Flashing

> ⚠️ **Slot B only.** This tree was brought up on slot B. Do not flash slot A.
> Always confirm the active slot with `fastboot getvar current-slot`.

### From fastboot (manual)

```bash
fastboot flash boot_b        out/target/product/tanzanite/boot.img
fastboot flash vendor_boot_b out/target/product/tanzanite/vendor_boot.img
fastboot --disable-verity --disable-verification flash vbmeta_b vbmeta.img
fastboot reboot recovery
```

Use the stock `vbmeta.img` from the matching firmware package. Flashing
`vbmeta` with verity/verification disabled is required for a custom recovery on
this device.

### From fastboot (scripted, slot B only)

```bash
device/xiaomi/tanzanite/flash_b.sh /path/to/stock/vbmeta.img
```

`flash_b.sh` first switches the active slot to B (`fastboot set_active b`)
and verifies `current-slot: b`, then flashes only `boot_b`, `vendor_boot_b`
and (when a stock `vbmeta.img` is passed) `vbmeta_b` with
verity/verification disabled. It never writes a `_a` partition. Without a
`vbmeta.img` argument `vbmeta_b` is left untouched.

### From the OrangeFox ZIP

The OrangeFox installer ZIP can be flashed from an existing custom
recovery. This tree's installer is patched to flash **slot B only**
(`vendor_boot_b`/`boot_b`/`recovery_b` — no `_a` partition is written) and
handles `vendor_boot` automatically. Read the installer output before
rebooting.

---

## Technical notes

### Why the recovery lives in a separate vendor ramdisk fragment

The stock `vendor_boot` contains two fragments:

- `rd00` — type 1 platform ramdisk (firmware + kernel modules)
- `rd01` — type 2 ramdisk named `recovery` (`/init`, `/system/bin/recovery`,
  `system/etc/recovery.fstab`)

The MTK bootloader selects the `recovery` fragment when booting recovery. The
earlier bootloop happened because the build merged recovery into `rd00` and
dropped `rd01`. The board flags now preserve both fragments.

### Kernel

The tree ships the stock 6.12.30 kernel (`prebuilt/Image`,
`md5 a94c9b010950e2547dbaccf699613887`) and its 208 stock modules. A 6.18 GKI
kernel was evaluated but cannot resolve 44 symbols against the stock modules,
so it is not shipped.

### Why recovery needs the full module set in its own fragment

When booting recovery, the MTK bootloader selects the type-2 `recovery`
fragment (`rd01`) only — the platform ramdisk (`rd00`) is not merged in the way
normal Android first-stage init sees it, and recovery never mounts
`vendor_dlkm`. Stock recovery's `rd01` therefore carries no modules and relies
on `vendor_dlkm`. Our recovery does not mount `vendor_dlkm`, so `device.mk`
stages the full `prebuilt/modules/` set (plus touch firmware) into the
recovery fragment as well. Earlier builds shipped only the 7-module touch
stack there, which is why USB/UFS/flashlight/haptics never loaded even though
`modules.load.recovery` listed 200 modules. Estimated compressed sizes:
`rd01` ≈ 49 MB, `rd00` ≈ 13 MB, DTB 0.2 MB — inside the 64 MiB
`vendor_boot` limit, but with only a few MB of headroom, so do not grow the
module set without re-checking.

---

## Testing

Before any release, run the OrangeFox maintainer test suite and archive a
recovery log for every operation. The checklist lives in
[docs/TESTING.md](docs/TESTING.md).

Quick smoke test:

```bash
adb devices
adb shell getprop ro.hardware          # expect mt6789
adb shell getprop sys.usb.configfs     # expect 1
adb shell ls /sys/class/udc            # expect musb-hdrc
adb pull /tmp/recovery.log
```

---

## AI-assisted development

This device tree was developed end-to-end with an AI coding agent
(**DeepSeek V4.1 Flash** running in **OpenCode**), working from the stock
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

---

## Maintainer

**lungmenhkm**

- Device tree: `https://gitlab.com/<your-namespace>/device_xiaomi_tanzanite`
- Branch: `fox_14.1`
- Recovery logs and test evidence: attach to releases / merge requests.

_This project is not affiliated with Xiaomi, Redmi, MediaTek or the OrangeFox
Recovery Project beyond being a community device tree._
