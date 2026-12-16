# LH7n CiRCLING kernel-lineage audit — 2026-12-16

## Scope

Read-only review of the public CiRCLING LH7n device tree and kernel-assets repository to determine whether they expose the stock TECNO POVA 5 V782 RU kernel source or build artifacts.

Target stock identity:
- Device: TECNO POVA 5 / LH7n
- Firmware: LH7n-H894LM-U-RU-250416V782
- Stock kernel release: 5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497

## Repositories inspected

- CiRCLING-Devices/device_tecno_LH7n, branch 16.2
- CiRCLING-Devices/device_tecno_LH7n-kernel, branch 16.2
- MillenniumOSS/android_device_millennium_common-kernel, branch sixteen-qpr2
- MillenniumOSS/android_kernel_common_android12-5.10, branch chihiro-rebase

## Findings

### 1. CiRCLING does not build the LH7n kernel from a device-specific source tree

The device tree BoardConfig.mk sets:
- KERNEL_PATH := device/tecno/LH7n-kernel
- COMMON_GKI_PATH := device/millennium/common-kernel
- TARGET_NO_KERNEL_OVERRIDE := true
- LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz

It separately packages the LH7n DTB/DTBO and vendor kernel modules from the device-specific assets repository. TARGET_KERNEL_SOURCE is pointed to common kernel headers for build-system integration, not to an LH7n stock kernel source tree.

The device repository's circle.dependencies explicitly includes the LH7n kernel-assets repo and the common Millennium kernel repository.

### 2. The common Chihiro kernel is a different kernel line

The common-kernel README states that chihiro/Image.gz is built from:
MillenniumOSS/android_kernel_common_android12-5.10/tree/chihiro-rebase

It describes Chihiro as the shared prebuilt GKI for devices including LH7n, LG7n, X678B and CK7n.

The inspected Chihiro source branch's top-level Makefile declares Linux 5.10.257. Its GKI defconfig sets CONFIG_LOCALVERSION="-KagamiChihiro-MillenniumTeam".

This is not the stock V782 kernel release 5.10.209. The source branch is useful as a later LH7n-oriented GKI reference, but not as the exact stock V782 source or a compatibility certificate.

### 3. Kernel-assets repository contents

The current CiRCLING LH7n kernel-assets tree contains:
- dtb/mt6789.dtb
- dtbo.img
- ramdisk/*.ko
- vendor_dlkm/*.ko
- module load lists

The current tree does not contain a device-specific Image.gz, vmlinux, System.map, or Module.symvers. The kernel-assets repository's commit history records removal of its local Image.gz and kernel headers when these were moved to the shared common-kernel repository.

The module assets are useful for static vendor-module research, but they do not supply the stock kernel export/CRC table.

### 4. Firmware provenance remains V781 GL, not V782 RU

The CiRCLING device tree's proprietary-files.txt begins:
# Unpinned blobs from LH7n-H894JKLM-U-GL-250416V781

That is the same global V781 provenance previously found in the MillenniumOSS LH7n proprietary-files list. It does not match the user's RU V782 build:
LH7n-H894LM-U-RU-250416V782.

Therefore, the public CiRCLING tree does not close the region/build provenance gap.

## Compatibility interpretation

This audit adds a useful independent confirmation of the ROM kernel architecture:
- device-specific LH7n DTB and vendor modules;
- a shared Chihiro GKI kernel image;
- proprietary userspace/vendor blobs sourced from V781 GL.

It does not provide the exact V782 RU kernel source, exact V782 Module.symvers, or a complete stock kernel export/CRC map. The 5.10.257 Chihiro GKI and V781 GL vendor assets must not be treated as equivalent to stock V782 RU.

Decision: KSUN LKM compatibility with stock HiOS V782 RU remains unverified. This audit is research-only. No module was loaded, no security setting was changed, and no boot image or device partition was modified.
