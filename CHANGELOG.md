# Changelog

## 2026-12-15 — Initial research baseline

- Создана документация проекта TECNO POVA 5 / LH7n.
- Зафиксированы сведения об устройстве, прошивке и kernel release.
- Добавлены известные фрагменты kernel config: KPROBES, MODULES, MODVERSIONS, OVERLAY_FS.
- Добавлена ссылка на официальный KernelSU Next.
- OnePlus Pad Go KSUN ZIP зафиксирован как исследовательский пример.
- Явно отмечено, что OnePlus ZIP не предназначен для прошивки на TECNO.
- Готовый образ или ZIP для TECNO LH7n пока не подтверждён.

## Правило ведения журнала

Каждый новый вывод должен иметь источник и статус:

- **Confirmed** — проверено на самом LH7n или подтверждено первичным источником.
- **Observed** — получено из диагностического вывода, но требует независимой проверки.
- **Candidate** — найдено как возможное направление исследования.
- **Rejected** — не подходит или недостаточно данных для безопасного применения.

## 2026-12-15 — Source audit update

- Found MillenniumOSS device tree for TECNO POVA 5 (LH7n).
- Confirmed BoardConfig uses boot header v4, generic kernel image, LZ4 ramdisk, DTB/DTBO and MT6789 platform settings.
- Found Chihiro prebuilt kernel reference for LH7n; its source branch Makefile reports Linux 5.10.257, unlike the user's stock 5.10.209.
- Found community reports that Mahiru Rose 5.0.2 KSUN includes KernelSU Next 1.1.1 and SUSFS 1.5.11 and lists LH7n among tested devices.
- Added explicit warning that model-level testing does not prove compatibility with firmware build 250416V782.
- No device partitions were modified; no ZIP was installed.

## 2026-12-15 — Mahiru release cross-check

- Confirmed the official Mahiru v6.0 Snowdrop KSUN asset and its published SHA-256.
- Release notes identify Linux 5.10.246, KernelSU Next 1.1.1, SusFS 1.5.2+ R23, and Clang 19.0.1.
- Community sources list LH7n among devices tested with Mahiru.
- Marked it as a stronger research candidate, not a confirmed match for stock HiOS V782.
- Noted that later Mahiru releases changed root variants; filenames alone are insufficient.
- Binary archive and installer script remain uninspected; no device writes performed.

## 2026-12-15 — Exact 5.10.209 KSUN build reference

- Inspected Enginex0/Super-Builders README, defconfig.fragment, KSUN workflow and device-profiles.json.
- Confirmed the project has a generic Android 12 / Linux 5.10.209 KernelSU-Next build path.
- Found the lake (Xiaomi Redmi 14C) profile with the same stock kernel release suffix, build timestamp and Clang 12.0.5 identity recorded for TECNO LH7n.
- Added GKI_5.10.209_KSUN_REFERENCE.md with the source links, configuration notes and limitations.
- Updated the main README to point to this reference.
- Clarified that the matching build identity is evidence of a shared GKI lineage, not proof of board, DTB/DTBO, vendor-module KMI or stock HiOS compatibility.
- No workflow was triggered, no artifact was downloaded or built, and no device image was changed or flashed.

## 2026-12-16 — Chihiro built-in KernelSU Next feasibility

- Added a dedicated section to `CHIHIRO_KSUN_AUDIT.md` based on current official KernelSU Next integration documentation and its Kconfig.
- Confirmed Chihiro `chihiro-rebase` defconfig explicitly contains `CONFIG_KPROBES=y`, `CONFIG_EXT4_FS=y`, `CONFIG_MODULES=y`, and `CONFIG_MODVERSIONS=y`.
- The fetched defconfig does not explicitly set `CONFIG_KPROBE_EVENTS`, `CONFIG_KSU_KPROBE_HOOKS`, or `CONFIG_KSU`; final generated config and source integration remain unverified.
- Clarified that built-in KSUN avoids requiring its own internal references to be exported for an external LKM, but does not solve the separate stock Transsion/MediaTek vendor-module ABI problem.
- Updated conclusion: Chihiro + built-in KSUN is a plausible research path, not a confirmed build or a stock V782-compatible kernel.
- No build, module load, image modification, boot or flash performed.

## 2026-12-16 — KSUN source integration script cross-check

- Inspected the current KernelSU-Next `dev` branch setup script and confirmed its source-tree integration mechanism: symlink `drivers/kernelsu`, add the KSU object to `drivers/Makefile`, and source the KSU Kconfig from `drivers/Kconfig`.
- Identified a documentation/source discrepancy around `CONFIG_KSU_KPROBE_HOOKS` and `CONFIG_KPROBE_EVENTS`: these are listed in current non-GKI documentation but were not found in the inspected `dev` source index/Kconfig.
- Added a warning to pin a specific KSUN revision and verify its own Kconfig before treating config options as requirements.
- The setup script was inspected only; it was not executed against Chihiro and no source tree was modified.

## 2026-12-16 — Chihiro build-system insertion-point check

- Fetched Chihiro `drivers/Makefile` and `drivers/Kconfig`; neither currently contains a KSUN entry.
- Confirmed the inspected KSUN Kconfig sets `CONFIG_KSU` default to `y` when its `KPROBES` and `EXT4_FS` dependencies are met; both are explicitly enabled in Chihiro's fetched defconfig.
- Recorded this as a predicted Kconfig outcome only; final generated config remains unverified.
- Source-level conclusion: expected insertion points and prerequisites are present, but exact revision pinning and device/vendor ABI integration remain open.

## 2026-12-16 — Stock V782 LKM route added to audit

- Added official KernelSU LKM mode behavior and current v3.0+ release policy.
- Derived the stock KMI label `5.10-android12-9` from the known release `5.10.209-android12-9`; noted that matching KMI alone does not prove complete module symbol/CRC compatibility.
- Preserved the earlier 90 missing GLOBAL symbol observation as a concern, not definitive proof; `/proc/kallsyms` is not a replacement for the exact stock build's `Module.symvers`.
- Added a warning not to assume `boot` vs `init_boot` from Android version alone.
- Distinguished community-tested Mahiru KSUN+SusFS custom kernels from the separate stock V782 LKM route.
- No image patch, module load or partition write performed.

## 2026-12-16 — Exact official LKM identity and newer CI artifacts

- Matched the user's previously analyzed `aarch64_android12-5.10_kernelsu.ko` SHA-256 exactly to the official KernelSU-Next v3.4.2 GitHub release asset (481,672 bytes; published 2026-10-13). Provenance confirmed; compatibility not confirmed.
- Found newer 2026-12-15 public CI artifacts for `android12-5.10`: aarch64 KSUN LKM and a separate SusFS guard LKM, both from dev commit `27f6c02a92446178d48e685abb76899e4be0562d`.
- Inspected build workflows: KSUN uses `CONFIG_KSU=m` in a KMI-selected DDK container; SusFS is built separately against the DDK KDIR. These are generic KMI builds, not builds against the exact LH7n V782 kernel tree.
- Clarified that the newer CI binaries differ from v3.4.2 and SusFS needs its own independent ABI audit.
- Next: static ELF comparison of the newer CI modules against the already examined v3.4.2 module; no loading, patching or flashing performed.

## 2026-12-16 — Static inspection of current KSUN CI module

- Downloaded and inspected Actions artifact `aarch64-android12-5.10-ksu-lkm` (artifact ID `16909075127`), without loading it.
- Extracted module SHA-256: `ddf044697c700ab94b245c7a9a3d51094d4465ad84aa4dae4a080824fc886e11`.
- ELF64 AArch64; 243 unique GLOBAL undefined symbols; `vermagic=5.10.252-dirty SMP preempt mod_unload modversions aarch64`; `__versions` section size 0.
- Attempted a preliminary comparison with the prior 104-symbol ABI-outside list, but a hand-transcribed symbol-name error was found; exact overlap count remains unverified pending comparison with the canonical saved list.
- Recorded the difference between the artifact's embedded vermagic and stock V782's known release `5.10.209-android12-9`; marked as a warning requiring source-level loader analysis, not a definitive incompatibility verdict.
- No module load, boot patch or partition write performed.

## 2026-12-16 — KSUN kallsyms loader discovery

- Inspected the pinned KSUN `dev` source and confirmed `ksuinit` loads `/kernelsu.ko` by resolving undefined ELF symbols against `/proc/kallsyms`, rewriting resolved entries to absolute addresses, then calling `init_module`.
- Confirmed the loader retries once after a vermagic mismatch by reading the kernel log and rewriting the module's vermagic string to the kernel-required value.
- This materially weakens the earlier concern based solely on missing `__ksymtab` entries and the embedded vermagic difference; it does not prove compatibility.
- The earlier check covered names only for 104 symbols and did not verify non-zero addresses or all 243 symbols in the newer CI module.
- Updated the next decisive test: compare every undefined symbol in the exact CI module with stock V782 `/proc/kallsyms`, checking non-zero addresses and unresolved names. No module was loaded.

## 2026-12-16 — MillenniumOSS LH7n kernel tree audit

- Inspected public repositories `MillenniumOSS/android_device_tecno_LH7n-kernel`, `android_device_tecno_LH7n`, and `android_kernel_common_millennium_android12-5.10`.
- The device-specific kernel-assets repository's `sixteen-mck` branch contains DTB/DTBO, ramdisk and prebuilt vendor modules; it is not the stock V782 kernel source/build output.
- The LH7n `lineage-24.0` BoardConfig selects `device/millennium/common-kernel/chihiro/Image.gz` as the kernel image. This is the custom-ROM Chihiro path, not the user's stock V782 image.
- The common Millennium kernel source repository is archived and is not proven to match the exact stock V782 build.
- Dropbox searches for `Module.symvers`, `System.map`, and `vmlinux` returned no matching files. The existing kheaders and full diagnostics archives could not be inspected through Dropbox text extraction because of response-size limits.
- Added `LH7N_MILLENNIUMOSS_KERNEL_TREE_AUDIT_2026-12-16.md`.
- Conclusion unchanged: no stock V782 ABI proof for a generic KSUN LKM; no module loaded and no device settings or partitions changed.

## 2026-12-16 — MillenniumOSS vendor module ELF spot-check

- Fetched and parsed four actual vendor_dlkm ELF modules from the public LH7n kernel-assets repository: `zram.ko`, `zsmalloc.ko`, `archcounter_timesync.ko`, and `transsion_resmonitor.ko`.
- All four have the exact same vermagic string as the user's stock V782 vendor modules: `5.10.209-android12-9-03722-g174995868616-dirty SMP preempt mod_unload modversions aarch64`.
- All four contain non-empty `__versions` sections (181, 60, 10, and 54 records respectively); sample CRCs agree with the precomputed partial MillenniumOSS vendor CRC observations.
- Recorded this as strong evidence of the same LH7n 5.10.209 vendor-module ABI family, not proof of byte-for-byte identity or KSUN compatibility.
- Updated `LH7N_KSUN_LKM_AUDIT_2026-12-16.md`; no modules loaded and no device settings or partitions changed.

- 2026-12-16: Added KSUN CI artifact symbol-overlap analysis: 114/243 undefined names overlap partial LH7n vendor CRC observations; the artifact's `__versions` section is empty, so this is not a CRC compatibility proof.

- 2026-12-16: Cross-checked the 243 KSUN imports against the exact AOSP android12-5.10.209_r00 MTK/Transsion KMI lists: 124 names in MTK list, 112 also seen in LH7n vendor CRC observations; still not a stock V782 export/CRC proof.

## 2026-12-16 — KSUN kallsyms zero-address handling audit

- Inspected pinned upstream `userspace/ksuinit/src/lib.rs` at commit `27f6c02a92446178d48e685abb76899e4be0562d`.
- Confirmed the loader temporarily attempts to set `kptr_restrict=1`, reads `/proc/kallsyms`, resolves undefined ELF symbols by name, rewrites resolved symbols as `SHN_ABS`, then calls `init_module`.
- Found no zero-address guard: a matching kallsyms entry with address `0` becomes `Some(0)` and is passed to the ELF symbol rebinder as an absolute address of `0`.
- If the sysctl write fails, the resolver instead returns an error before attempting module load. Whether the write succeeds on stock LH7n V782 is unknown; no runtime test was performed.
- Clarified that the prior 243-name all-zero kallsyms dump is neither proof of missing symbols nor usable compatibility evidence, but exposes a source-level risk if those zero values reach the resolver.
- Added `LH7N_KSUN_KALLSYMS_ZERO_ADDRESS_AUDIT_2026-12-16.md`.
- No module was loaded, no security settings were changed, and no boot image or partition was modified.

## 2026-12-16 — KSUN v3.4.2 vs CI loader comparison

- Fetched the official v3.4.2 source at commit `4c706b5938665866ebe16944a481a7b91e3396af` and compared it with CI source commit `27f6c02a92446178d48e685abb76899e4be0562d`.
- Confirmed both revisions use the same kptr_restrict read/write/restore approach.
- Confirmed the v3.4.2 inline kallsyms resolver has no zero-address guard: matching symbols are unconditionally rebound as SHN_ABS with the parsed address.
- The newer CI refactor has equivalent behavior: a matching address `0` becomes `Some(0)` and is bound as SHN_ABS at address `0`.
- Both versions leave unmatched names undefined for the kernel's normal exported-symbol resolver and retain a separate vermagic retry path.
- Updated `LH7N_KSUN_KALLSYMS_ZERO_ADDRESS_AUDIT_2026-12-16.md`. This remains a source-level finding; whether `kptr_restrict` can be changed by the loader on stock LH7n V782 is unknown and was not tested.
- No module was loaded, no security settings were changed, and no boot image or partition was modified.

## 2026-12-16 — KSUN LKM alternative resolver and fallback audit

- Read the official v3.4.2 `userspace/ksuinit/src/lib.rs` loader path end-to-end.
- Found one address-discovery path for the LKM: `/proc/kallsyms`; no second resolver (kprobe, `kallsyms_lookup_name`, or `symbol_get`) in that userspace loader implementation.
- Clarified that unmatched names remain undefined and may be handled by the kernel's ordinary exported-symbol resolver, while matched names are rebound as `SHN_ABS` absolute addresses.
- Recorded why name presence is not ABI proof with `CONFIG_MODVERSIONS=y`: normal unresolved imports can undergo export/CRC checks, whereas userspace-prebound absolute symbols do not follow that same undefined-import path.
- Confirmed the inspected v3.4.2 and CI LKM artifacts have empty `__versions` sections, so they provide no usable per-import CRC list for exact V782 comparison.
- No module was loaded and no security settings or device partitions were changed.

## 2026-12-16 — Cross-OEM GKI release lineage re-check

- Repeated global GitHub searches for the exact stock kernel release suffix and found it reported across multiple unrelated OEM devices, including Infinix MT6789, Lenovo tablets, Motorola PAROS and DuoQin MT8786.
- Confirmed the suffix is useful evidence of shared Android 12 GKI 5.10.209 lineage, but is not a unique identifier for TECNO's complete vendor kernel source or ABI.
- Reviewed ApexSU's generic GKI/LKM eligibility wording and classified it as a coarse manager heuristic, not device-specific import/export/CRC validation.
- Repeated Dropbox searches for `Module.symvers`, `System.map`, `vmlinux` and related kernel-build terms; no matching files returned. This does not exclude nested archives or other account locations.
- Compatibility decision unchanged: no stock V782 KSUN LKM compatibility proof; no module loaded and no device settings or partitions changed.

## 2026-12-16 — TWRP device-tree kernel-source audit

- Inspected the public `twrpdtgen/android_device_tecno_TECNO-LH7n` repository at commit `c494b98ee2e655622af8e36a45d016e075d4980b`.
- BoardConfig declares `TARGET_KERNEL_SOURCE := kernel/tecno/TECNO-LH7n` and `TARGET_KERNEL_CONFIG := TECNO-LH7n_defconfig`, but also sets `TARGET_FORCE_PREBUILT_KERNEL := true` and points to `prebuilt/kernel`.
- The complete tracked tree at that commit contains `prebuilt/dtb.img` but no tracked `prebuilt/kernel`, kernel source subtree, defconfig, `Module.symvers`, `System.map`, or `vmlinux`.
- Scoped GitHub code search found no separate kernel-source or Module.symvers results in that repository.
- Classified this as TWRP packaging metadata, not evidence of an available stock V782 kernel source/build output.
- Compatibility decision unchanged: no stock V782 KSUN LKM ABI proof; no kernel image or module built, loaded, modified, or flashed.

## 2026-12-16 — LH7n vendor repository and blob audit

- Inspected the Axion LH7n manifest and identified separate device, kernel-assets, common-kernel, and vendor repositories.
- Inspected recursive Git trees for `Evolution-X-Devices/vendor_tecno_LH7n` (`bka`) and `MillenniumOSS/android_vendor_tecno_LH7n` (`sixteen-qpr2`); neither tree contains `.ko`, `modules.load`, `vendor_dlkm`, `Module.symvers`, or kernel image paths.
- HiCo's source inventory identifies the Evolution-X vendor source at commit `c1d1bb138c6bacfcde654a3cfa8fba0316ecf591`, but its captured inventory has only 10 thermal configuration files.
- The MillenniumOSS device tree's proprietary-files list labels its blobs as originating from `LH7n-H894JKLM-U-GL-250416V781`, not the user's `LH7n-H894LM-U-RU-250416V782`.
- Added `LH7N_VENDOR_REPOSITORY_BLOB_AUDIT_2026-12-16.md`.
- Conclusion unchanged: these ROM vendor repos do not supply stock V782 kernel source or symbol CRC artifacts; generic KSUN LKM compatibility remains unverified. No module was loaded and no device image or partition was changed.
