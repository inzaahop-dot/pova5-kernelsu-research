# LH7n GKI / Chihiro research — 2026-12-15

## New verified lead

MillenniumOSS has a public device tree for TECNO POVA 5 (LH7n):
- Device tree: https://github.com/MillenniumOSS/android_device_tecno_LH7n
- Device-specific kernel payloads/modules: https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel
- Common kernel payload: https://github.com/MillenniumOSS/android_device_millennium_common-kernel
- Common kernel source: https://github.com/MillenniumOSS/android_kernel_common_android12-5.10/tree/chihiro-rebase

The LH7n BoardConfig.mk explicitly:
- sets `TARGET_BOARD_PLATFORM := mt6789`;
- uses `LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz`;
- takes device-specific ramdisk and vendor_dlkm modules from `android_device_tecno_LH7n-kernel`;
- declares `TARGET_KERNEL_SOURCE := $(COMMON_GKI_PATH)/kernel-headers`.

The common-kernel README explicitly identifies KagamiChihiro (`chihiro/Image.gz`) as the kernel intended for devices that cannot handle MGLRU, and names LH7n among those devices. It points to the Chihiro source branch above.

## What this establishes

- There is an actual LH7n community build architecture using a common GKI kernel image plus LH7n-specific vendor modules.
- The LH7n module repository contains module metadata for the MT6789 vendor stack, including `mali_kbase_mt6789`, `ged`, `fpsgo`, and the MediaTek GPU/power modules.
- The Chihiro defconfig enables `CONFIG_KPROBES=y`, `CONFIG_MODULES=y`, `CONFIG_MODVERSIONS=y`, and `CONFIG_KALLSYMS_ALL=y`; these are useful prerequisites to investigate for KernelSU-Next.
- The Chihiro build config is Android 12 / 5.10 KMI generation 9 and includes both `android/abi_gki_aarch64_mtk` and `android/abi_gki_aarch64_transsion` symbol lists.

## Critical version mismatch

The currently inspected Chihiro source branch is **Linux 5.10.257**, not the user's stock **5.10.209**. Its defconfig also has a Chihiro-specific localversion and enables CFI/LTO. It is therefore a real LH7n-oriented GKI reference, but it is NOT an exact source match for stock V782 and must not be treated as a ready-to-flash replacement.

The stock release string `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497` also appears on unrelated devices. The string identifies a shared kernel base/build lineage, not the TECNO vendor tree.

## Separate GKI reference

The repository https://github.com/xerootg/linux-duoqin-f25pro documents a clean build from AOSP `android12-5.10.209_r00` using clang-r416183b and provides a live `.config` snapshot. It reports the same stock release string and build timestamp, but the device is DuoQin on MT8786, not TECNO MT6789. It is useful for understanding the 5.10.209 GKI core only; it does not prove LH7n module compatibility.

## Next checks before any KSUN build

1. Compare the user's live `/proc/config.gz` / saved config with Chihiro's defconfig and resolved config.
2. Compare the user's loaded vendor module imports/CRC values with the exact GKI 5.10.209 KMI symbol lists and with the candidate Chihiro kernel's exported symbols.
3. Establish whether the V782 stock kernel is genuinely GKI/KMI-compatible in the same way as the Millennium LH7n build.
4. Only then choose a KSUN integration path and build target. No image should be flashed based on version-string similarity alone.

## Safety status

Research only. No flashing, booting candidate images, changing partitions, or modifying the phone was performed.