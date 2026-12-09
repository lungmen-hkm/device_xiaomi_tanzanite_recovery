# Credits

This device tree would not exist without the work of many people and
projects.

## Projects

- **[OrangeFox Recovery Project](https://gitlab.com/OrangeFox)** — the recovery
  this tree targets, its vendor tree, and the official build system.
- **[Team Win Recovery Project (TWRP)](https://github.com/minimal-manifest-twrp)**
  — the recovery base and device-tree conventions.
- **[SebaUbuntu's TWRP device tree generator](https://github.com/SebaUbuntu/TWRP-device-tree-generator)**
  — the initial skeleton that this tree started from.
- **[LineageOS / AOSP](https://source.android.com/)** — Android 14 platform
  sources.

## Device-specific references

- **[@puuuuh](https://github.com/puuuuh)** — `recovery_device_xiaomi_tanzanite`
  reference tree (MT6789 bootctrl, MTK USB init, Mitee crypto service layout).
- **[@gbrsaski20](https://github.com/gbrsaski20)** — `twrp_tanzanite`
  reference tree (MT6789 flashlight bridge, OrangeFox device manifest).

## Tools

- **OpenCode** and **DeepSeek V4.1 Flash** — AI-assisted development, code
  review, reverse engineering of the stock images, and documentation.
- **Android SDK platform-tools**, **mkbootimg/unpack_bootimg**, `lz4`, `cpio`,
  and the usual GNU/Linux toolchain.

## Maintainer

- **lungmenhkm** — device bring-up, testing and maintenance.

If you believe you should be credited here and are not, please open an issue
or a merge request.
