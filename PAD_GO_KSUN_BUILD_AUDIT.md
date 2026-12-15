# OnePlus Pad Go KSUN build pipeline audit

Date: 2026-12-15

**Purpose:** static research reference for TECNO POVA 5 LH7n. This is not a compatible image and must not be flashed to TECNO.

## Confirmed device profile

Source: https://raw.githubusercontent.com/WildKernels/OnePlus_KernelSU_SUSFS/main/configs/a14/OP-PAD-GO.json

The WildKernels profile for OP-PAD-GO declares:

- SoC label: `helio_g99` (MT6789 family)
- build branch: `wild/mt6789`
- manifest: `oneplus_pad_go_u.xml`
- Android GKI base: `android12`
- kernel line: `5.10`
- OS: `A14`
- compiler: Clang r416183c
- SUSFS enabled

The profile's `blacklist_modules` includes `kernelsu` among OnePlus-specific modules. This is a OnePlus build configuration detail, not a generic setting to copy to TECNO.

## Manifest: what is actually built

Source: https://raw.githubusercontent.com/WildKernels/OnePlus_KernelSU_SUSFS/main/manifests/a14/oneplus_pad_go_u.xml

The manifest pins:

- `OnePlusOSS/android_kernel_oneplus_mt6789`, branch `oneplus/mt6789_u_14.0.0_onepluspad_go`, placed under `kernel-5.10` and linked into `kernel_platform/common`.
- `OnePlusOSS/android_kernel_modules_oneplus_mt6789`, same branch.
- Android kernel build tools and Clang prebuilts from CodeLinaro.
- WildKernels AnyKernel3 at a pinned commit.

This is important: the working package is built from a **paired OnePlus kernel source + OnePlus vendor kernel-modules source**, not from a generic GKI image alone. That vendor pairing is device-specific and cannot be carried over to LH7n.

## Exact KernelSU Next integration observed in workflow

Source: https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/blob/main/.github/actions/build-kernel/action.yml

The build action explicitly:
1. Downloads and runs the official KernelSU Next `kernel/setup.sh` script.
2. Initializes the KernelSU-Next submodule.
3. Adds the KernelSU config to `arch/arm64/configs/gki_defconfig`:
   ```
   CONFIG_KSU=y
   CONFIG_KSU_KPROBES_HOOK=n
   ```
4. Runs `gki_defconfig` and then `olddefconfig`.
5. Builds the kernel Image.
6. Packages that Image using the device's AnyKernel3 tree.

Therefore this Pad Go KSUN build is a **built-in KernelSU Next configuration** (`CONFIG_KSU=y`), not evidence of an LKM-only install. The workflow also has separate SUSFS config additions; SUSFS is optional and not required to establish basic KSUN feasibility.

## What this tells us about LH7n

Positive:
- A public MT6789 / Android 14 / Linux 5.10.209 device has a documented KSUN build.
- The integration mechanism is clear and reproducible at source level: KSUN setup script + `CONFIG_KSU=y` + matching kernel build.
- The Pad Go source includes a paired vendor-modules repository, showing why kernel version/SoC match alone is insufficient.

Still unresolved for TECNO LH7n V782:
- Exact stock kernel source commit corresponding to `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`.
- LH7n's complete vendor kernel module source and exact Module.symvers / exported symbol CRC set.
- Exact kernel config after `olddefconfig` for the TECNO build.
- Matching boot/vendor_boot header-v4 layout, DTB/DTBO and vendor ramdisk.
- Whether stock LH7n's GKI KMI exports allow a built-in KSUN integration without changing vendor-module compatibility.

## Practical research conclusion

The most useful transferable information is the **KSUN integration method**, not the OnePlus kernel image or AnyKernel ZIP.

For LH7n, the eventual research target should be the exact TECNO/Transsion 5.10.209 source and vendor-module set. Only after matching the stock ABI/config and boot packaging can a separate build be evaluated. Do not copy the OnePlus Pad Go config wholesale: its device-specific modules, build flags, and packaging are not LH7n values.

No build was started and no phone partitions were changed.
