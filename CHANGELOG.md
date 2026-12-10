# Changelog

All notable changes to this device tree are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and
this project adheres to [Semantic Versioning](https://semver.org/) for the
maintainer patch version only.

## [Unreleased]

### Added
- Initial public device tree for the Redmi Note 14 4G (`tanzanite`, MT6789).
- GKI header v4 `vendor_boot` layout with a dedicated type-2 `recovery`
  ramdisk fragment, matching the stock MTK fragment layout.
- Stock 6.12.30 kernel, DTB and 208 stock kernel modules.
- FocalTech FT3519T touch stack (module, firmware and load order).
- MTK Mitee / KeyMint / Gatekeeper userspace staged for FBE work.
- Build, flashing and testing documentation.

### Fixed
- Recovery bootloop caused by merging the recovery ramdisk into the platform
  ramdisk and dropping the `recovery` vendor ramdisk fragment.
- Touch input on the 6.12 GKI kernel.

### Fixed (pending on-device verification)
- Recovery fragment (`rd01`) now carries the full stock module set plus touch
  firmware, staged from `prebuilt/modules/` via `PRODUCT_COPY_FILES`. Earlier
  builds shipped only the 7-module touch stack there, so USB/UFS/flashlight/
  haptics never loaded.
- USB switched from the legacy `/sys/class/android_usb` init to a configfs
  gadget (`musb-hdrc`) in `init.recovery.usb.rc`;
  `TW_EXCLUDE_DEFAULT_USB_INIT := true`.
- Flashlight: `flashlight.ko`/`flashlights.ko` added to the module load list,
  `/tmp/flashlight` brightness bridge, `OF_FLASHLIGHT_ENABLE := 1`.
- Haptics: `transient` trigger on `/sys/class/leds/vibrator`.
- Slot switching via the stock MTK AIDL boot service
  (`android.hardware.boot-service.mtk` + `libmtk_bsg.so`), which updates both
  the misc bootloader control block and the UFS BootLU;
  `OF_USE_AIDL_BOOT_CONTROL := 1`.
- FBE: `TW_INCLUDE_CRYPTO` enabled (auto-enables FBE + metadata decrypt);
  Mitee/KeyMint 4.0/Gatekeeper services wired up with `persist.fstab`.

### Known issues
- The fixes above are implemented in-tree but not yet verified on hardware.
- Flashing, backup and restore have not been fully validated yet.

See [README.md](README.md#status) for the current status matrix.
