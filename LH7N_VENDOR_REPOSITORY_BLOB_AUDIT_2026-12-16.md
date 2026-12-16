# LH7n vendor repository and proprietary blob audit — 2026-12-16

## Scope

Inspected two public vendor repositories referenced by LH7n Android ROM manifests:

1. [Evolution-X-Devices/vendor_tecno_LH7n](https://github.com/Evolution-X-Devices/vendor_tecno_LH7n), branch `bka`.
2. [MillenniumOSS/android_vendor_tecno_LH7n](https://github.com/MillenniumOSS/android_vendor_tecno_LH7n), branch `sixteen-qpr2`.

Also inspected:
- [AxionAOSP LH7n manifest](https://github.com/AxionAOSP/device_manifests/blob/23448bcd5e86bacb0b91e1055716ea01dbb3c8af/LH7n.xml)
- [MillenniumOSS proprietary-files.txt](https://github.com/MillenniumOSS/android_device_tecno_LH7n/blob/996797e841abdbb73c1cc2b5579b384ad8be1efc/proprietary-files.txt)
- [HiCo source.json](https://github.com/FebriCahyaa/HiCo/blob/a61cad023aa65bfce21e46bda1016045ad5b9c80/stock/blobs/rom-vendor-blobs/tecno__lh7n/source.json)

## Confirmed findings

- The Axion manifest explicitly references a separate LH7n vendor repository at `vendor/tecno/LH7n`, branch `sixteen-qpr2`, alongside separate device-kernel and common-kernel repositories.
- The Evolution-X vendor repository's default branch is `bka`; its recursive Git tree contains 1,539 entries and no `.ko`, `modules.load`, `vendor_dlkm`, `Module.symvers`, or kernel image paths.
- The MillenniumOSS vendor repository's `sixteen-qpr2` recursive tree contains 1,549 entries and likewise no `.ko`, `modules.load`, `vendor_dlkm`, `Module.symvers`, or kernel image paths.
- HiCo's inventory identifies the Evolution-X vendor source as branch `bka`, commit `c1d1bb138c6bacfcde654a3cfa8fba0316ecf591`, but its captured source inventory contains only 10 thermal configuration files.
- The MillenniumOSS device tree's `proprietary-files.txt` identifies its unpinned proprietary blobs as originating from `LH7n-H894JKLM-U-GL-250416V781`, not the user's `LH7n-H894LM-U-RU-250416V782`.

## Assessment

These vendor repositories are useful for Android userspace proprietary blobs and ROM assembly. They are not kernel source/build-output repositories and do not provide the stock kernel's symbol export map or CRC table.

The V781 blob provenance is close in product/build naming but is not the exact V782 firmware. It must not be silently treated as an exact match.

## Conclusion for KSUN

This search does not close the stock V782 kernel ABI gap. No exact V782 `Module.symvers`, `System.map`, `vmlinux`, or kernel source revision was found in these vendor repositories. The generic KSUN LKM remains unverified for stock V782.

No module was loaded, no kernel or boot image was modified, and no device partition or security setting was changed.
