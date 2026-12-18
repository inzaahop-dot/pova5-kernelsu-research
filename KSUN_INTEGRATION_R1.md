# KernelSU Next source integration — revision 1

Status: **source-integration scaffold only; not a device kernel build**.

## Target and pinned upstream revision

- Device reference: TECNO LH7n, stock firmware V782.
- Stock kernel release: `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`.
- Google common-kernel lineage reference: `android12-5.10-2024-05_r4`, commit `7c6bbcca33e1734642601acf07a14140116fa956`.
- KernelSU-Next source revision pinned for this integration: `27f6c02a92446178d48e685abb76899e4be0562d`.

The KSUN revision is pinned because its `kernel/setup.sh` and `kernel/Kconfig` were inspected together. Do not silently update it to `dev` or latest.

## What this change provides

- `scripts/integrate-ksun.sh`: idempotent source-tree integration for a clean Android common kernel source checkout.
- `config/ksun.fragment`: only the options actually declared/required by the pinned KSUN Kconfig.
- This document records the integration boundary and validation gates.

The script:
1. locates `drivers/` (or `common/drivers/`);
2. clones KernelSU-Next if absent and checks its origin;
3. fetches and checks out the exact pinned commit;
4. links `drivers/kernelsu` to the KSUN kernel source;
5. adds the KSUN Makefile and Kconfig entries if missing.

It intentionally does not delete files, run a build, modify boot images, package an AnyKernel ZIP, or flash anything.

## Configuration facts from the pinned source

The pinned `kernel/Kconfig` declares `CONFIG_KSU` with dependencies `KPROBES && EXT4_FS` and defaults it to enabled. Therefore the fragment contains:

- `CONFIG_KPROBES=y`
- `CONFIG_EXT4_FS=y`
- `CONFIG_KSU=y`

Do **not** add `CONFIG_KSU_KPROBE_HOOKS` or `CONFIG_KPROBE_EVENTS` based only on older/current documentation: neither symbol was found in the pinned `kernel/Kconfig` inspected for this revision. The final generated `.config` must be checked after Kconfig resolution.

## Important scope limit

This integration scaffold is for source-tree plumbing. It does not mean the stock TECNO V782 kernel source has been recovered. The Google r4 commit is the identified upstream lineage reference, not proof that its source alone reproduces all TECNO vendor modifications.

It also does not provide:
- LH7n MT6789 vendor driver source or the generated V782 `Module.symvers`;
- the exact stock V782 kernel config;
- device DTB/DTBO and boot/vendor_boot packaging inputs;
- proof that a rebuilt kernel preserves the stock vendor-module ABI.

The public Millennium/Chihiro tree is a useful LH7n device-layout reference, but its inspected kernel branches are newer than stock V782. Do not combine those trees and describe the result as a stock V782 rebuild.

## Required validation before calling this a device integration

1. Obtain and pin the exact V782 kernel source/base and its vendor patch set.
2. Recover the exact stock `.config` and build toolchain identity.
3. Apply this pinned KSUN source integration to a disposable source worktree.
4. Run Kconfig resolution and confirm `CONFIG_KSU=y`, `CONFIG_KPROBES=y`, and `CONFIG_EXT4_FS=y`.
5. Build only in a reproducible environment; retain the complete build log and artifact hashes.
6. Compare the resulting kernel ABI against the V782 vendor-module requirements and verify the LH7n DTB/DTBO and boot layout independently.

Until those gates pass, status remains **research-only**. No phone-side changes are part of this repository change.

## Upstream source references

- KSUN setup script at pinned revision: https://github.com/KernelSU-Next/KernelSU-Next/blob/27f6c02a92446178d48e685abb76899e4be0562d/kernel/setup.sh
- KSUN Kconfig at pinned revision: https://github.com/KernelSU-Next/KernelSU-Next/blob/27f6c02a92446178d48e685abb76899e4be0562d/kernel/Kconfig
- Google common-kernel lineage commit: https://android.googlesource.com/kernel/common/+/7c6bbcca33e1734642601acf07a14140116fa956


## Exact Chihiro prebuilt source pin (2026-12-18 correction)

The current published LH7n Chihiro `Image.gz` was traced to source commit `64f3fa590c50062bfba48099084a218be27ce7db` in `MillenniumOSS/android_kernel_common_millennium_android12-5.10`. That source is Linux 5.10.275. The earlier 5.10.257 `chihiro-rebase` branch is not the exact source commit named by the latest prebuilt update and must not be used as the active target.

The integration scaffold is now pinned to this exact 5.10.275 source commit:
- `scripts/check-chihiro-source.sh` performs a read-only source identity/config/ABI preflight.
- `scripts/integrate-ksun.sh` now refuses to edit a source tree unless its Git HEAD equals the exact pinned Chihiro commit and its Makefile identifies 5.10.275.

The exact source defconfig enables KPROBES, MODULES, MODULE_UNLOAD, MODVERSIONS, EXT4_FS, Full LTO and CFI. Its drivers/Makefile and drivers/Kconfig have no pre-existing KSUN entries. This establishes that the planned source integration has valid insertion points at this exact source revision; it does not establish a successful build.

A four-module LH7n CRC spot-check against this exact 5.10.275 ABI and actual vendor/ramdisk provider exports resolved all 572 imported-symbol records with zero CRC mismatches. The remaining vendor modules and exact DTB/DTBO/module asset pairing are still pending.

**Status remains research-only.** The checker and integration script have not been run against a local Chihiro source worktree; no build was started, and no image or device partition was modified.
