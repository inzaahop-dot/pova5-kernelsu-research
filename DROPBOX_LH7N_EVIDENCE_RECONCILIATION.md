# Dropbox /lh7n evidence reconciliation — 2026-12-17

This document reconciles the existing user-provided Dropbox folder `/lh7n` before any source integration claims are made.

## Folder inventory

The recursive listing completed with 29 files and no further pages. The folder is not simply a source checkout. It contains:
- stock V782 runtime/configuration and module diagnostics;
- stock kernel config and kernel headers archive;
- generic GKI / Mahiru candidate ZIPs and static audits;
- KSUN LKM and CFI compatibility reports;
- large kallsyms and module metadata dumps.

No complete TECNO vendor kernel source checkout or full V782 build workspace was identified in this folder listing.

## High-value stock V782 evidence

### Exact stock build and configuration

`stock_kernel_config.txt` contains the actual running V782 kernel config dump and compiler identity:
- Kernel: `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`
- Build: `LH7n-H894LM-U-RU-250416V782`
- Clang: Android clang 12.0.5, toolchain commit `c935d99d7cf2016289302412d708641d52d2f7ee`
- `CONFIG_KPROBES=y`
- `CONFIG_MODULES=y`
- `CONFIG_MODVERSIONS=y`
- The device's separate read-only config summary in `MAHIRU_DEVICE_AUDIT_20261217_221654.txt` also confirms `CONFIG_LTO_CLANG_FULL=y` and `CONFIG_CFI_CLANG=y`.

This is materially better than relying on a generic Android 12 / 5.10 defconfig. It should be preserved as the baseline for any future reproducible build. The config must still be reconciled with the exact source tree before building.

### Kernel headers

`kheaders-5.10.209.tar.xz` is present (3,606,600 bytes), as is `config-5.10.209.gz`. A separate audit reports permission denied while attempting to read `/sys/kernel/kheaders.tar.xz`; that does not establish that the archived Dropbox copy is invalid. The archive itself has not yet been extracted and verified here.

### Device modules and partitions

`v782report.txt` and `LH7N_ROOT_READONLY_MODULE_AUDIT.txt` record the MTK/Transsion vendor module set, including Mali MT6789, FPSGO, cpufreq_sugov_ext and other platform components. The device audit records boot_a/boot_b, vendor_boot_a/vendor_boot_b and dtbo_a/dtbo_b partition nodes. These are device integration requirements, not source files.

The newer `MAHIRU_DEVICE_AUDIT_20261217_221654.txt` confirms the active slot is `_a`, and lists both `/dev/block/by-name/boot_a` and `vendor_boot_a`. It does not list a separate `init_boot` partition. Thus any future offline patch workflow must be based on the actual boot/vendor_boot layout and ramdisk placement, not assume Android 14 implies init_boot.

## KSUN LKM audit: important correction

`v782ru_ksun_audit_report.json` is a static analysis of the official KSUN v3.4.2 module with SHA-256:

`9978f9f6b791d9cae8ccab204b4084bb5f5cda5e7641c01809429a93f046a970`

The report records:
- 230 imported symbols;
- no missing or zero-address entries in the captured V782 symbol map;
- CFI type-ID comparison: 26 matched, 5 unmatched;
- module vermagic: `5.10.252-dirty SMP preempt mod_unload modversions aarch64`;
- the module imports the VFS namespace also present in the V782 kernel.

This corrects the overly pessimistic earlier summary that treated the import list as unresolved. The static symbol-name/address coverage is encouraging, but it does not prove runtime compatibility. The five unmatched CFI type IDs remain unresolved, and the report does not prove that the loader's symbol rebinding plus the module's CFI behavior is safe on this exact full-LTO/CFI kernel. No load test should be inferred from this report.

The detailed `KSUN_CFI_DEEP_AUDIT.txt` confirms the candidate module has a `__cfi_check` section and records the five unmatched items as wrappers/helpers including `ksu_wrapper_sendpage`, `ksu_wrapper_remap_file_range`, `ksu_prune_allowlist`, `ksu_get_feature`, `ksu_set_feature`, and `ksu_feature_apply_forced`. The report's own symbol listing shows these functions/jump-table entries inside the module; this does not establish that the matching kernel-side type IDs exist. The candidate module's `vermagic` remains `5.10.252-dirty`, and its `__versions` section is empty in the recorded ELF section listing. Treat it as an interesting static candidate, not an approved LKM for this phone.

## Public source research: a real LH7n build lineage exists, but is not stock V782

A new public-source lead was identified in the MillenniumOSS organization:

- `android_kernel_common_android12-5.10` has Chihiro branches.
- `android_device_tecno_LH7n` is the POVA 5 device tree.
- `android_device_millennium_common-kernel` documents the prebuilt Chihiro kernel as the option for LH7n and explicitly says it is for devices that cannot handle MGLRU, including LH7n.
- The LH7n `BoardConfig.mk` points `LOCAL_KERNEL` to `device/millennium/common-kernel/chihiro/Image.gz`, sets `BOARD_USES_GENERIC_KERNEL_IMAGE := true`, boot header v4, separate DTBO, and installs vendor modules from a separate LH7n kernel/prebuilt directory.

This is a genuine LH7n-oriented GKI source/build lineage, unlike a random MTK 5.10 image. But it is not the V782 stock source tree:
- Chihiro branch versions checked: `chihiro-dev` = 5.10.250, `chihiro-rebase` = 5.10.257, `chihiro-main` = 5.10.260, `chihiro-lnx-stable` = 5.10.264.
- The latest checked `chihiro-lnx-stable` `gki_defconfig` enables KPROBES, MODULES, MODULE_UNLOAD, MODVERSIONS, Full LTO and CFI, but has no `CONFIG_KSU` entry.
- The device tree's kernel path is a prebuilt generic GKI image plus prebuilt vendor modules; it does not expose a matching V782 vendor kernel source checkout.

Therefore Chihiro is a possible *separate custom GKI kernel base* for a future controlled build/integration investigation, not proof that we have the exact 5.10.209 V782 source. Adding KSUN to it would be a distinct kernel build path and would still require checking vendor module ABI compatibility and the actual boot/vendor_boot packaging. No build or device test has been done.

## Candidate kernel findings

### rama982 GKI v1.11

`rama982_deep_report.txt` identifies a kernel image with banner:

`5.10.209-rama982-gki-v1.11-ksu-gef65a86e71bd`

It contains KernelSU strings and is based on Linux 5.10.209. However:
- its AnyKernel script targets the generic `boot` partition and disables device checks;
- it is not shown to be built from the TECNO V782 source tree;
- its build uses Android Clang 18.0.0, unlike stock V782 Clang 12.0.5;
- the audit reports key LH7n MTK GPU symbols absent, including `mali_kbase_mt6789` and `mtk_gpufreq_mt6789`.

Therefore it is a useful reference for the existence of a 5.10.209 KSUN-enabled generic GKI image, but not a compatible replacement for the stock LH7n kernel.

### Mahiru v26.0.2 Snowdrop KWS

The Mahiru reports identify a 5.10.250 kernel and compare its config to stock V782. The final audit reports 5,360 stock options, 5,416 Mahiru options, 5,355 common options, and 19 differing values among common options. It records a change from stock Full LTO to Thin LTO, as well as other config changes such as TCP congestion defaults. It does not establish matching vendor module CRCs or a complete V782 source/build provenance.

The deeper ABI audit confirms the image banner is `5.10.250-Mahiru-v26.0.2-Snowdrop-KWS-MillenniumTeam+`. It also records that stock `Module.symvers` and stock `System.map/vmlinux` were unavailable to that audit, and the module inventory / undefined-symbol extraction outputs were empty. Its AnyKernel script targets `BLOCK=boot` and calls `flash_boot`. Mahiru is a separate community kernel lineage, not the stock V782 source base, and the audit did not establish its ABI against the V782 vendor modules.

## What is actually available vs missing

| Item | Status |
|---|---|
| Exact stock V782 kernel release string | Present |
| Stock V782 kernel config | Present |
| Stock toolchain identity | Present |
| Stock module inventory / metadata | Present |
| Stock symbol snapshot / compatibility report | Present |
| Kernel headers archive | Present; archive integrity/extraction still to verify |
| LH7n-oriented Chihiro GKI source lineage | Publicly available; separate from V782 |
| Exact V782 kernel source checkout | Not identified |
| Transsion/MediaTek vendor source patch set for V782 | Not identified |
| Exact V782 source commit / manifest | Not identified |
| Matching V782 `Module.symvers` from source build | Not identified |
| Reproducible V782 build scripts and full build log | Not identified |
| Confirmed KSUN runtime compatibility under stock CFI | Not established |

## Updated conclusion

The Dropbox folder is not random clutter: it contains valuable, detailed stock V782 evidence that was not incorporated into the first PR scaffold. The most useful additions are the actual stock config/toolchain, module inventory, kernel headers archive, and a more complete KSUN CFI/import audit.

The new reports narrow the next step further: the generic KSUN LKM has encouraging symbol-name coverage, but unresolved CFI type IDs, a different vermagic build string, and an empty recorded `__versions` section prevent treating it as compatible. Mahiru and rama982 are not validated replacements for V782. The actual boot layout also points to `boot` plus `vendor_boot`, not an assumed `init_boot`.

The Chihiro source is now the strongest public lead for a separate LH7n-oriented GKI build path, but it is newer than stock V782 and does not include KSUN in the checked defconfig. It should not be mixed into the V782 integration branch without explicitly changing the project goal to a custom GKI kernel.

The next valid engineering step is to verify and unpack the archived headers, then locate the exact V782 source manifest/vendor patch tree and matching build metadata. In parallel, Chihiro can be retained as a separate, clearly labelled research candidate. The generic rama982 image and newer Mahiru tree must not be relabelled as stock V782.

No module was loaded, no kernel was built, and no device partition was changed during this reconciliation.
