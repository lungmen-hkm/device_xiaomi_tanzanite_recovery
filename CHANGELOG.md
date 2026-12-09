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
- Stock 6.12.30 kernel, DTB and 211 stock kernel modules.
- FocalTech FT3519T touch stack (module, firmware and load order).
- MTK Mitee / KeyMint / Gatekeeper userspace staged for FBE work.
- Build, flashing and testing documentation.

### Fixed
- Recovery bootloop caused by merging the recovery ramdisk into the platform
  ramdisk and dropping the `recovery` vendor ramdisk fragment.
- Touch input on the 6.12 GKI kernel.

### Known issues
- USB ADB/MTP enumeration is not working in the current baseline.
- Flashlight and haptic feedback are not wired up yet.
- FBE / metadata `/data` decryption is disabled in the pre-crypto baseline.
- Active-slot switching needs the MTK bootctrl HAL.
- Flashing, backup and restore have not been fully validated yet.

See [README.md](README.md#status) for the current status matrix.
