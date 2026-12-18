

## 2026-12-16 — Google GKI r4 identity matched to V782 kernel release

- Matched the user's kernel suffix g7c6bbcca33e1-ab12029497 to Google's official android12-5.10-2024-05_r4 tag: commit 7c6bbcca33e1734642601acf07a14140116fa956 and CI build 12029497.
- Confirmed the Google commit timestamp (2024-06-28 14:58:53 +0100) converts to 13:58:53 UTC, exactly matching the user's stock kernel build banner.
- Updated LH7N_V782_GKI_MONTHLY_BRANCH_LINEAGE_AUDIT_2026-12-16.md with the exact tag object, commit, tree and CI artifact references.
- Clarified that this is strong base-lineage evidence, not proof the installed TECNO kernel is byte-identical to Google's CI artifact; vendor patches/config differences and the actual V782 whitelist/Module.symvers remain unknown.
- Noted that Google's later May 2024 r6 tag contains a subsequent Transsion ABI update; it must not be conflated with the r4 baseline.
- KSUN LKM compatibility remains unverified. Research only; no modules loaded and no device settings or partitions changed.


## 2026-12-16 — Transsion KMI r5/r6 delta checked against V782 r4 lineage

- Compared Google's matched android12-5.10-2024-05_r4 commit with its later r5/r6 child ABI update.
- Confirmed the later Transsion ABI update adds six fsnotify functions and modifies both the AArch64 ABI XML and Transsion KMI list.
- Recorded that these six additions must not be attributed to the r4 baseline identified by the V782 kernel release.
- Checked the public CI build reference 12029497; the available page reader did not expose a browsable artifact manifest or Module.symvers/vmlinux/abi_symbollist.raw files.
- Updated LH7N_V782_GKI_MONTHLY_BRANCH_LINEAGE_AUDIT_2026-12-16.md with the ABI delta and artifact retrieval status.
- Exact V782 generated whitelist, Module.symvers and vendor delta remain unavailable; KSUN LKM compatibility remains unverified.
- Research only; no modules loaded and no device settings or partitions changed.


## 2026-12-16 — Exact Google r4 KMI lists recovered

- Retrieved the exact `android/abi_gki_aarch64_mtk`, `android/abi_gki_aarch64_transsion`, base AArch64 list, and `build.config.gki.aarch64` from the public AOSP mirror at the matched r4 commit.
- Confirmed r4 build config includes both MTK and Transsion KMI lists and enables strict non-listed KMI trimming/enforcement.
- Exact r4 MTK list: 2,802 unique names; its blob is byte-identical to the `android12-5.10.209_r00` MTK list.
- Corrected the prior Transsion count: 84 belongs to r00; the matched r4 snapshot contains 135 names. The later r5/r6 child adds six fsnotify names, reaching 141.
- Updated `LH7N_V782_GKI_MONTHLY_BRANCH_LINEAGE_AUDIT_2026-12-16.md` with exact blob SHAs, source links, and the count correction.
- These are exact upstream r4 KMI allowlists, not the device-generated `abi_symbollist.raw` or a complete V782 export/CRC map. KSUN LKM compatibility remains unverified.
- Research only; no modules loaded and no device settings or partitions changed.


## 2026-12-16 — KSUN LKM imports checked against exact r4 KMI lists

- Re-downloaded the upstream CI artifact `aarch64-android12-5.10-ksu-lkm` (artifact ID `16909075127`) and verified ZIP and extracted module SHA-256 hashes.
- Reconfirmed 243 unique undefined imports and an empty `__versions` section.
- Against exact r4 KMI lists: 124 imports occur in MTK, 0 in Transsion, and 119 occur in none of the base/MTK/Transsion lists.
- The r5 Transsion update adds six fsnotify names; five are imported by this KSUN module. This is a concrete KMI-list mismatch signal, not proof of absent exports or guaranteed load failure.
- Added the artifact identities, counts, five-name overlap, and interpretation limits to `LH7N_V782_GKI_MONTHLY_BRANCH_LINEAGE_AUDIT_2026-12-16.md`.
- V782 generated whitelist, actual exports/provider map, and import CRC comparison remain unavailable. KSUN LKM compatibility remains unverified.
- Research only; no modules loaded and no device settings or partitions changed.


## 2026-12-16 — Generic DDK CI validation limits documented

- Traced KSUN CI job 152732651096 to `ghcr.io/ylarod/ddk-min:android12-5.10-20261202`, with generic KDIR `/opt/ddk/kdir/android12-5.10` and Clang `r416183b`.
- DDK mapping identifies a generic `android12-5.10-lts` source branch; it does not identify the exact V782 Google r4 source snapshot or generated vendor ABI whitelist.
- DDK README explicitly disclaims full kernel-module compatibility guarantees.
- DDK `patch_modpost()` intentionally disables export checking and documents why the extended version-name list is empty. This explains why the generic build's empty version metadata is not evidence of V782 CRC compatibility.
- CI's `check_symbol` uses the DDK container's generic `vmlinux`; it does not validate the module against V782's export/provider map and CRC table.
- Recorded LFS pointer SHA-256/size metadata for the generic source and kdir-min archives; actual LFS payloads and V782 generated ABI artifacts remain unavailable through the GitHub mirror.
- Updated `LH7N_V782_GKI_MONTHLY_BRANCH_LINEAGE_AUDIT_2026-12-16.md`. Compatibility remains unverified; no module was loaded and no device settings or partitions changed.


## 2026-12-16 — MT6789 RS4 KMI cross-reference

- Reviewed the public itel RS4 (S666LN / MT6789) stock 5.10 kernel project as an independent comparison.
- Its 198-module vendor set uses `module_layout=0x7c24b32d`, matching the value observed in the LH7n vendor-module CRC sample.
- Its stock kernel vermagic is `5.10.237-android12-9-gf280f42a626b`, unlike LH7n V782's 5.10.209 build. Matching module_layout alone does not establish complete ABI equivalence.
- Reviewed its KMI gate methodology: per-import CRC comparison against generated `vmlinux.symvers`, module-provider accounting, and optional reference-set provenance / unresolved-export baseline.
- The RS4 repo does not publish its generated symvers in the tracked tree or reviewed release assets. It is a useful cross-device clue, not V782's missing ABI map.
- Added the result and limitations to the GKI lineage audit.


## 2026-12-16 — Older official GKI symvers cross-check

- Found a public, provenance-recorded Android 12 / 5.10.43 GKI `Module.symvers` from Ethereal.
- Its source is Google `android12-5.10-m2107`, commit `5b153f189546d4dc818931f58fd5b5d16f445d41`, official build ID `7618735`; compiler is Clang `r416183b`.
- Compared 5,317 generic vmlinux exports with the 2,734 LH7n vendor-module CRC observations: 1,446 overlapping CRCs, all 1,446 exact matches, zero mismatches.
- Compared generic KSUN LKM imports: 142/243 occur in the older generic symvers; 114 imports also occur in LH7n vendor observations and all 114 CRCs match that generic baseline.
- The old symvers is not the V782 r4 build; 101 KSUN imports are absent from the old table, which does not prove they are absent from V782. The exact V782 generated ABI whitelist/export/CRC artifacts remain missing.
- Added counts, provenance, source links, and limitations to the GKI lineage audit.


## 2026-12-16 — LH7n vendor CRCs cross-checked against generic GKI symvers

- Recovered an independently published Android 12 / 5.10 GKI `Module.symvers` with provenance: source commit `5b153f189546d4dc818931f58fd5b5d16f445d41`, kernel 5.10.43, build 7618735, Clang r416183b.
- Compared 2,734 unique LH7n vendor-module symbol/CRC pairs: 1,446 exact matches, zero CRC mismatches among matched names, and 1,288 names absent from the older generic GKI table.
- `module_layout` matches exactly at CRC `0x7c24b32d`.
- The baseline is an older 2021 GKI build, not LH7n V782's 2024 build 12029497. This corroborates common GKI ABI lineage but does not validate all V782 exports or KSUN imports.
- Added exact provenance, blob identity, counts, and limitations to the GKI lineage audit. No device changes or module loading.


## 2026-12-16 — LH7n vendor symbols cross-referenced with r4 KMI

- Of 1,288 LH7n vendor-observed symbols absent from the older generic 5.10.43 GKI symvers, 9 are present in the exact May 2024 r4 KMI lists: 8 MTK and 1 Transsion.
- Recorded the nine symbol names and clarified that the older generic symvers is not a completeness baseline for the V782 device.
- The other 1,279 absent names remain unresolved and may be vendor-specific or module-provided interfaces.
- Added the cross-reference to the GKI lineage audit. No device changes or module loading.


## 2026-12-17 — Chihiro LH7n vendor-module set cross-check

- Rechecked the MillenniumOSS LH7n device tree across LineageOS 23.2/24.0, Axion 16.2 and PixelOS 16.2 branches. The device tree selects the Chihiro common GKI Image.gz and loads device-specific DTB/DTBO, ramdisk modules and vendor_dlkm modules from the LH7n kernel-assets repository.
- Compared stock V782 v782report.txt modules.load with MillenniumOSS/android_device_tecno_LH7n-kernel branch sixteen-mck vendor_dlkm/modules.load: exact 177/177 name and order match.
- Parsed four vendor module ELF files (board_temp, mali_kbase_mt6789, fpsgo and cpufreq_sugov_ext). All have stock 5.10.209 vermagic, __versions sections, and module_layout CRC 0x7c24b32d; their file sizes match the corresponding entries in the user's stock report.
- Inspected Chihiro chihiro-rebase kernel/module.c: when module CRCs are present, same_magic ignores the first release token and checks remaining vermagic flags; the loader then validates module_layout and imported-symbol CRCs. Therefore the 5.10.209/5.10.257 prefix difference alone is not a compatibility verdict.
- Rechecked Chihiro chihiro-rebase: 5.10.257, KPROBES/MODULES/MODULE_UNLOAD/MODVERSIONS/EXT4/LTO/CFI enabled, no existing KSUN entries in drivers/Makefile or drivers/Kconfig.
- Rechecked pinned KSUN revision 27f6c02a92446178d48e685abb76899e4be0562d; its Kconfig requires KPROBES and EXT4_FS, with CONFIG_KSU default y.
- Updated CHIHIRO_KSUN_AUDIT.md and README.md. Work is isolated in branch work/chihiro-ksun-lh7n-r1.
- Full per-symbol CRC comparison against the exact Chihiro kernel exports remains unavailable. No kernel build, module load, boot or flash was performed.

## 2026-12-18 — Chihiro prebuilt provenance corrected to exact 5.10.264 source

- Inspected the MillenniumOSS common-kernel `sixteen-qpr2` commit that updates Chihiro's published `Image.gz`.
- Its commit message explicitly identifies source branch `chihiro-lnx-stable` and source commit `fc7c7a17a1f0cced21503002d8dda7ce9c0ea2cf`.
- Read the Makefile at that exact source commit: Linux version is 5.10.264. Corrected the previous assumption that `chihiro-rebase` 5.10.257 was the source for this published image.
- Recorded published image Git blob `de4b3e212626f7fb58427ed71f574d67e78775ca` (16,686,965 bytes) from common-kernel branch `sixteen-qpr2`.
- Confirmed the inspected `build.config.gki.aarch64` contains many KMI lists beyond base/MTK/Transsion and enables strict KMI trimming/enforcement. Earlier three-list counts remain preliminary only.
- Exact pairing between this 5.10.264 Image.gz and LH7n `sixteen-mck` vendor_dlkm modules, plus complete imported-symbol CRC validation, remains unresolved.
- Decision remains NO-GO for installation/flashing. Research only; no kernel was built, loaded, installed, or flashed.


## 2026-12-18 — Exact 5.10.264 source-commit KMI lists rechecked

- Re-read `build.config.gki.aarch64` at the exact published-image source commit `fc7c7a17...`, not only at `chihiro-rebase`.
- Confirmed the exact commit uses base AArch64 plus many additional KMI lists, including MTK and Transsion, with strict non-listed KMI trimming/enforcement.
- Captured exact base, MTK, Transsion list blob SHAs and the exact `gki_defconfig` blob SHA.
- Confirmed the exact source commit's `drivers/Makefile` and `drivers/Kconfig` do not yet contain KSUN integration entries.
- Complete candidate-kernel export/CRC data and the exact Image.gz-to-vendor-module pairing remain unresolved; NO-GO for installation/flashing remains.
