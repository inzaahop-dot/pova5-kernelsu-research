# LH7n TWRP device-tree kernel-source audit — 2026-12-16

## Scope

Static inspection of the public repository:
- Repository: https://github.com/twrpdtgen/android_device_tecno_TECNO-LH7n
- Default branch: `vext_lh7n_h894-user-12-SP1A.210812.016-651368-release-keys`
- Inspected commit: `c494b98ee2e655622af8e36a45d016e075d4980b`
- Primary file: [BoardConfig.mk](https://github.com/twrpdtgen/android_device_tecno_TECNO-LH7n/blob/c494b98ee2e655622af8e36a45d016e075d4980b/BoardConfig.mk)

This is a TWRP device tree, not an identified stock V782 kernel source checkout.

## Confirmed BoardConfig facts

The inspected `BoardConfig.mk` declares:

- `TARGET_KERNEL_CONFIG := TECNO-LH7n_defconfig`
- `TARGET_KERNEL_SOURCE := kernel/tecno/TECNO-LH7n`
- `TARGET_FORCE_PREBUILT_KERNEL := true`
- `TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel`
- `TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilt/dtb.img`
- `TARGET_BOARD_PLATFORM := mt6789`
- `BOARD_BOOTIMG_HEADER_VERSION := 4`

The decisive detail is that the build configuration forces the prebuilt-kernel path. The source/config variables are declared, but this repository does not establish that the source tree is present or used to build the kernel.

## Repository tree check

The complete Git tree at the inspected commit contains:
- `prebuilt/dtb.img`
- no tracked `prebuilt/kernel`
- no `kernel/tecno/TECNO-LH7n` source subtree
- no tracked `TECNO-LH7n_defconfig`
- no `Module.symvers`, `System.map`, or `vmlinux`

A scoped GitHub code search for `TECNO-LH7n_defconfig`, `prebuilt/kernel`, `kernel/tecno/TECNO-LH7n`, and `Module.symvers` found only the BoardConfig references for the first three and no Module.symvers result.

## Assessment for stock HiOS V782 / KSUN

**Confirmed:** this public TWRP device tree contains LH7n recovery build metadata and a DTB prebuilt, and its BoardConfig explicitly forces a prebuilt kernel path.

**Not established:** the missing prebuilt kernel file's contents/provenance, the referenced kernel source directory, the exact stock V782 source commit, or any stock V782 symbol export/CRC table.

**Conclusion:** this repository does not close the stock V782 kernel-source or KSUN LKM ABI gap. Its `TARGET_KERNEL_SOURCE` line must not be treated as proof that the actual source is included. No kernel image or module was built, loaded, modified, or flashed.

## Next useful evidence

A source archive or build output demonstrably tied to the exact V782 release is still needed. The useful artifacts would be the actual kernel source revision and build outputs such as `Module.symvers`, `System.map`, or an exact matching `vmlinux`; a generic device tree or a kernel version string alone is insufficient.
