# LH7n MillenniumOSS Kernel Tree Audit — 2026-12-16

## Scope

Static inspection of the public MillenniumOSS LH7n device repositories and the user's Dropbox research folder. No device settings, partitions, boot images, or modules were changed or loaded.

## Repositories inspected

- Device-specific kernel assets: https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel
  - Default branch: `sixteen-mck`
  - Repository metadata reports it as public and not archived.
  - Root contains `dtb/`, `dtbo.img`, `ramdisk/`, and `vendor_dlkm/`.
  - `dtb/` contains `mt6789.dtb`.
  - `vendor_dlkm/` contains prebuilt `.ko` files.
  - The inspected root does not provide a kernel source tree or a stock V782 `Image`/build output.
- LH7n Android device tree: https://github.com/MillenniumOSS/android_device_tecno_LH7n
  - Inspected branch: `lineage-24.0`.
  - Its `BoardConfig.mk` sets:
    - `KERNEL_PATH := $(DEVICE_PATH)-kernel`
    - `COMMON_GKI_PATH := device/millennium/common-kernel`
    - `TARGET_NO_KERNEL_OVERRIDE := true`
    - `LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz`
  - It uses prebuilt DTB/DTBO and vendor modules from the device-specific kernel-assets repository, while the kernel image comes from the common Chihiro tree.
- Common kernel source: https://github.com/MillenniumOSS/android_kernel_common_millennium_android12-5.10
  - Default branch: `millennium-dev`.
  - Repository is archived.
  - This is a common Android 12 / 5.10 source reference, not demonstrated to be the exact TECNO V782 kernel build.

## Dropbox search

Searched the connected Dropbox for:
- `Module.symvers`
- `System.map`
- `vmlinux`
- `symvers 5.10.209`
- `kernel source LH7n V782`

No matching files were returned by Dropbox search. The existing `kheaders-5.10.209.tar.xz` and full diagnostics ZIP could not be inspected through the text-extraction endpoint because its response-size limit was exceeded. This is a tooling limitation, not evidence that the archives lack relevant files.

## Relevance to stock LH7n V782 + KSUN

The public MillenniumOSS device tree is useful evidence of a working LH7n custom-ROM build layout, but it does not establish compatibility with the user's stock kernel:

- The device tree's selected kernel image is Chihiro, not the stock V782 image.
- The device-specific repository supplies device assets and prebuilt vendor modules; it is not the exact stock kernel build tree.
- No stock V782 `Module.symvers`, `System.map`, or `vmlinux` was found in the connected Dropbox search.
- Therefore, this source cannot be used as proof that a generic KSUN LKM matches the stock kernel's exported symbols, CRCs, CFI/LTO configuration, or ABI.

## Current conclusion

**Research only — no KSUN LKM compatibility verdict change.** The MillenniumOSS repositories are useful for understanding LH7n device integration and the Chihiro custom-ROM kernel path, but they do not close the stock V782 ABI evidence gap. Do not treat their kernel assets as a drop-in stock V782 KSUN solution.

## Next evidence needed

A build-matched stock V782 kernel artifact set or source package containing the exact kernel configuration and symbol-version data (especially `Module.symvers`), or another independently verifiable build output tied to the exact stock kernel build ID.
