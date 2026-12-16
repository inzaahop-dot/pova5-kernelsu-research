# LH7n V782 GKI monthly-branch lineage audit — 2026-12-16

## Target identity

- Device: TECNO POVA 5 / LH7n / MT6789
- Firmware: LH7n-H894LM-U-RU-250416V782
- Stock kernel release: 5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497
- Stock kernel build banner: #1 SMP PREEMPT Fri Jun 28 13:58:53 UTC 2024

## 1. Exact build-config clue from the user's V782 file

Re-fetched /lh7n/stock_kernel_config.txt from the user's Dropbox and confirmed:

- CONFIG_CC_VERSION_TEXT = Android Clang 12.0.5, based on r416183b
- CONFIG_KPROBES=y
- CONFIG_LTO_CLANG_FULL=y
- CONFIG_CFI_CLANG=y
- CONFIG_MODULES=y
- CONFIG_MODVERSIONS=y
- CONFIG_TRIM_UNUSED_KSYMS=y
- CONFIG_UNUSED_KSYMS_WHITELIST points to:
  /mnt/disks/build-disk/src/android/common-android12-5.10-2024-05/out/android12-5.10/common/abi_symbollist.raw

This identifies the May 2024 Android common 5.10 build tree naming and confirms that the build used a generated ABI symbol whitelist. The path is provenance metadata, not by itself a complete source or ABI identity.

## 2. Exact Google release-tag match

Google's official Gitiles page for tag android12-5.10-2024-05_r4 reports:

- Tag object: 228c5eaa646a74d55b750bf5df5516cf65db687a
- Tagged commit: 7c6bbcca33e1734642601acf07a14140116fa956
- Commit tree: 7aaacd65eb090f0ed563f7cb9a8fa92403c3c916
- Release label: android12-5.10 May 2024 release 4
- CI artifact build: 12029497, target kernel_aarch64

The user's stock kernel release contains the abbreviated commit identity g7c6bbcca33e1 and build suffix ab12029497. Both correspond to the commit and CI build named by Google's r4 tag page.

There is also a timestamp match: the Google commit's committer timestamp is Fri Jun 28 14:58:53 +0100, equivalent to 13:58:53 UTC, matching the user's kernel banner:
#1 SMP PREEMPT Fri Jun 28 13:58:53 UTC 2024.

This is strong evidence that the V782 kernel's recorded base identity is the Google android12-5.10-2024-05_r4 source commit and CI build 12029497. It is substantially stronger than matching only the 5.10.209 release number or branch-name path.

Important boundary: this does not prove that the installed TECNO kernel is byte-for-byte the unmodified Google CI artifact. The vendor may have applied downstream patches, changed the configuration, or rebuilt using the same commit/build identity. The exact build inputs and output binary have not been compared.

Official references:
- https://android.googlesource.com/kernel/common/+/refs/tags/android12-5.10-2024-05_r4
- https://ci.android.com/builds/submitted/12029497/kernel_aarch64/latest

## 3. What the May 2024 build path and GKI configuration mean

The stock config enables TRIM_UNUSED_KSYMS and points it at generated abi_symbollist.raw. Consequently, the final symbol availability depends on the actual whitelist supplied to the build, not only on the source tree's potential exports.

The Android common GKI build configuration declares a base AArch64 KMI list and additional platform/vendor lists, including MTK and Transsion in the relevant May 2024 branch lineage. This explains why generic AOSP-only symbol counts are not enough to establish the LH7n export set.

Google's later May 2024 r6 tag records a subsequent Transsion ABI update adding six fsnotify functions to the ABI definition and Transsion symbol list. That is a later release than r4; it must not be silently treated as part of the r4 baseline.

Still missing:
- the exact V782 generated abi_symbollist.raw
- V782 Module.symvers / vmlinux / System.map
- the exact vendor-local patch/config delta, if any, relative to the r4 source commit
- the complete provider/export and CRC map for the installed V782 kernel

## 4. Cross-device corroboration

The same compiler identity and May 2024 CONFIG_UNUSED_KSYMS_WHITELIST path were found in public stock configs for TECNO LI9, Infinix NOTE 30 and DuoQin Qin F25.

These other devices corroborate reuse of the same build environment and branch naming, but do not establish identical device ABI or CRCs.

The DuoQin Qin F25 project reports 11,860 matching exported-symbol CRCs against its own stock vmlinux after rebuilding its own kernel. Its hardware is MT8786. That result belongs only to the DuoQin device and cannot be transferred to TECNO LH7n.

## 5. KSUN LKM implications

The exact r4 lineage narrows the source baseline for future ABI analysis. It does not by itself certify a generic KSUN LKM.

The official KSUN v3.4.2 and examined CI LKM artifacts have an empty __versions table, while the stock V782 kernel enables MODVERSIONS. The loader's kallsyms path also encounters zero-valued addresses on this device. These are separate unresolved compatibility concerns.

A name appearing in an AOSP KMI list, a vendor module CRC sample, or /proc/kallsyms is not equivalent to proving that the exact stock kernel exports that symbol with the required CRC and semantics.

## 6. Compatibility conclusion

**Decision: KSUN LKM compatibility with stock HiOS V782 RU remains unverified.**

The kernel release commit, CI build number, build banner timestamp, and May 2024 output-path clue now converge on Google android12-5.10-2024-05_r4 / build 12029497. This is a strong source-lineage match, not a complete binary/ABI match.

Research only: no modules loaded, no security settings changed, and no boot image or partition modified.


## 7. Transsion KMI delta after the matched r4 baseline

Google's official May 2024 r5/r6 tag pages identify commit `03a8268611bed4f80f1ef8a6faae29b58934a536` as a child of the matched r4 commit `7c6bbcca33e1734642601acf07a14140116fa956`.

That child commit is titled `ANDROID: GKI: Update symbols to symbol list` and its ABI change summary records six newly added fsnotify functions:

- `fsnotify_add_mark`
- `fsnotify_alloc_group`
- `fsnotify_destroy_mark`
- `fsnotify_init_mark`
- `fsnotify_put_group`
- `fsnotify_put_mark`

The change updates both `android/abi_gki_aarch64.xml` and `android/abi_gki_aarch64_transsion`. Therefore these six additions belong to the later r5/r6 ABI update, not the r4 commit identified by the user's kernel release string.

This is useful for avoiding a false-positive ABI comparison: do not use the later Transsion list as if it were the exact r4 baseline. It still does not establish the final TECNO V782 whitelist, because the user's config points to a generated `abi_symbollist.raw` and its actual contents remain unavailable.

The currently indexed Android common `build.config.gki.aarch64` also lists MTK and Transsion as additional KMI lists. That current branch file is architectural context only; it is not substituted for the exact r4 file snapshot.

## 8. Build artifact retrieval status

Google's r4 tag page exposes the CI build reference `12029497/kernel_aarch64/latest`. Direct inspection through the available public page reader did not expose a browsable artifact manifest or the contents of `Module.symvers`, `vmlinux`, or `abi_symbollist.raw`.

No public indexed result for build ID `12029497` plus those filenames was found in this pass. This is a retrieval limitation, not proof that the CI build never produced such files. The exact build outputs remain the best next target if an artifact manifest or archive can be obtained.


## 9. Exact r4 KMI list snapshot recovered from the source mirror

The exact r4 source snapshot was queried through the public `aosp-mirror/kernel_common` mirror at commit `7c6bbcca33e1734642601acf07a14140116fa956`. This recovered the files that the Google Gitiles page reader did not expose directly.

Exact r4 files and blob identities:

- `android/abi_gki_aarch64_mtk`: blob `4accdf1c433f5d870311d3b8ebdd99a853d0e5d8`; 2,802 unique symbol names.
- `android/abi_gki_aarch64_transsion`: blob `3870b27f06fde7f59f3f3613144e9131840e0eb0`; 135 unique symbol names.
- `android/abi_gki_aarch64`: blob `57914f291962e4b51885ee2cf3f3e449764a034f`; 2 entries in the base list.
- `build.config.gki.aarch64` at the same commit explicitly includes both `android/abi_gki_aarch64_mtk` and `android/abi_gki_aarch64_transsion` in `ADDITIONAL_KMI_SYMBOL_LISTS`. It also sets `TRIM_NONLISTED_KMI=1`, `KMI_SYMBOL_LIST_STRICT_MODE=1`, and `KMI_ENFORCED=1`.

### Correction to the earlier Transsion count

The previously cited count of 84 belongs to the older `android12-5.10.209_r00` snapshot, not the matched May 2024 r4 snapshot.

A direct file comparison found:

- MTK list at r4 and `android12-5.10.209_r00` is byte-identical: same blob SHA `4accdf1c433f5d870311d3b8ebdd99a853d0e5d8`, 2,802 unique names.
- Transsion list at `android12-5.10.209_r00`: 84 names, blob `d238c721db9e590082a3f8f278dfd01266c5ed7c`.
- Transsion list at matched r4: 135 names, i.e. 51 additional names relative to r00. These include block-layer/SCSI symbols and Android block-I/O vendor-hook tracepoint names.
- The later r5/r6 child commit `03a8268611bed4f80f1ef8a6faae29b58934a536` adds exactly six fsnotify names to the r4 Transsion list, taking it from 135 to 141. This independently matches Google's published r5/r6 ABI change summary.

This corrects the earlier use of the r00 Transsion count as a proxy for r4. The exact r4 lists are now available as source snapshots, but they are still the upstream Google KMI allowlists, not the device's generated `abi_symbollist.raw` or the installed kernel's complete export/CRC map. Vendor build inputs may further constrain or alter the final result.

Source snapshots:
- https://github.com/aosp-mirror/kernel_common/blob/7c6bbcca33e1734642601acf07a14140116fa956/android/abi_gki_aarch64_mtk
- https://github.com/aosp-mirror/kernel_common/blob/7c6bbcca33e1734642601acf07a14140116fa956/android/abi_gki_aarch64_transsion
- https://github.com/aosp-mirror/kernel_common/blob/7c6bbcca33e1734642601acf07a14140116fa956/build.config.gki.aarch64
- https://github.com/aosp-mirror/kernel_common/blob/android12-5.10-2024-05_r5/android/abi_gki_aarch64_transsion

Compatibility conclusion is unchanged: KSUN LKM compatibility with stock HiOS V782 RU remains unverified.


## 10. KSUN CI LKM imports compared with the exact r4 KMI lists

The upstream GitHub Actions artifact `aarch64-android12-5.10-ksu-lkm` (artifact ID `16909075127`, workflow commit `27f6c02a92446178d48e685abb76899e4be0562d`) was re-downloaded for a read-only ELF check.

Artifact and module identities:

- Artifact ZIP SHA-256: `e523fd2795ca295d188962621ad5935bdd2d9206ad40bceb57507b3183439db4`
- Extracted `android12-5.10_kernelsu.ko` SHA-256: `ddf044697c700ab94b245c7a9a3d51094d4465ad84aa4dae4a080824fc886e11`
- ELF64 AArch64 relocatable module.
- 243 unique undefined/imported symbol names.
- Vermagic: `5.10.252-dirty SMP preempt mod_unload modversions aarch64`.
- `__versions` section is present but empty (zero bytes).

Compared those 243 imports with the exact r4 KMI files recovered above:

- 124/243 names occur in the r4 MTK KMI list.
- 0/243 occur in the r4 Transsion KMI list.
- 1/243 occurs in the base AArch64 list; that same name is also in the MTK list.
- 119/243 names occur in none of those three lists.

The r5 Transsion list adds six fsnotify names. Five of those six are imported by this KSUN LKM: `fsnotify_add_mark`, `fsnotify_alloc_group`, `fsnotify_destroy_mark`, `fsnotify_init_mark`, and `fsnotify_put_mark`. The sixth added name, `fsnotify_put_group`, is not among the module's undefined imports. Therefore the module's Transsion-list overlap changes from 0 at r4 to 5 at r5.

### Interpretation boundary

This is a concrete KMI-list mismatch signal for the generic KSUN CI LKM relative to the matched r4 baseline. It is not, by itself, proof that those symbols are absent from the installed V782 kernel or that loading must fail: the KMI lists are not a substitute for the device's generated `abi_symbollist.raw`, actual export table, provider mapping, and CRCs. The module's empty `__versions` section also prevents a direct per-import CRC comparison.

The result strengthens the reason not to treat the generic Android12/5.10 LKM as verified for V782. No module was loaded; this was archive/ELF metadata inspection only.


## 11. Generic DDK image and CI symbol-validation limitations

The exact KernelSU-Next CI job was traced to the DDK image definition and its upstream build toolkit.

### What the CI actually used

- Workflow job: `152732651096`, run `49597859292`, source commit `27f6c02a92446178d48e685abb76899e4be0562d`.
- Container: `ghcr.io/ylarod/ddk-min:android12-5.10-20261202`.
- DDK environment: `KDIR=/opt/ddk/kdir/android12-5.10`, `ARCH=arm64`, `LLVM=1`, `LLVM_IAS=1`.
- Clang path/version: `clang-r416183b`, matching the compiler version recorded in the user's stock config, but not proving matching source, config, generated ABI list, or CRC set.
- The DDK mapping labels the generic source branch `android12-5.10-lts`; it does not identify the user's exact Google r4 commit or the generated V782 vendor ABI whitelist.
- The `ddk-min` Dockerfile explicitly extracts a generic Android source archive plus `kdir-min`; its own image description says the kdir is prepared with `modules_prepare` only.

### Critical DDK warning and modpost patch

The DDK project's README explicitly says it does not guarantee full compatibility and recommends using the complete kernel source when full compatibility is required.

More importantly, the DDK source's `build/build-ddk.py::patch_modpost()` intentionally:
- comments out `check_exports(mod);`
- comments out assignment of the resolved export provider module;
- documents that this leaves the extended version-name list empty.

The same source comments explain that this patch relaxes modpost symbol validation so external modules can reference symbols not present in `Module.symvers`. The generic CI's empty `__versions` section is consistent with this DDK build design; it is not evidence that the stock V782 CRC requirements have been met.

The CI log then runs:
`./check_symbol <kernelsu.ko> /opt/ddk/kdir/android12-5.10/vmlinux`

That checker was previously inspected: it checks whether undefined names appear in the supplied `vmlinux` symbol table, but it does not compare the module's imported CRCs against V782's `Module.symvers`, nor does it establish the target kernel's export/provider rules. The log shows this generic DDK `vmlinux`, not a V782 artifact.

### DDK archive provenance

The public DDK-prebuilts mirror exposes Git LFS pointer metadata for the exact generic Android 12/5.10 inputs:

- Source archive: SHA-256 `57407f8a162630ca687e197656209dff08a3bb1aba9b96b7ff9a94ce7af991f0`, 144,992,542 bytes.
- Minimal kdir archive used by `ddk-min`: SHA-256 `bdc3fa7cee8b5f17ef56a20a8ad2203eea7c13c5100ed69a2b92bd02188570ae`, 100,093,555 bytes.
- Full kdir archive (not the one selected by the `ddk-min` Dockerfile): SHA-256 `d685c97dd58f8eeda71530946dc639d801554663c5d169ccca62d813d20b4e30`, 685,331,664 bytes.

The actual LFS payloads are not included in the GitHub mirror; only pointer metadata is available through this route. The source archive's LFS pointer does not itself expose a source commit hash or the generated `abi_symbollist.raw`.

### Conclusion

This closes an important ambiguity: the generic KSUN CI artifact is built in a deliberately minimal DDK environment whose own maintainer warns that it is not a full-compatibility environment, and whose modpost patch deliberately relaxes export validation. The generic CI success and its `check_symbol` pass must not be interpreted as validation for TECNO V782.

No exact V782 `Module.symvers`, `vmlinux`, or generated `abi_symbollist.raw` has been recovered. KSUN LKM compatibility remains unverified. This was static repository/archive/log analysis only; no module was loaded and no device setting or partition was changed.

Source references:
- https://github.com/Ylarod/ddk/blob/8f7ccf83755992689a9da696f84c9c26710dec59/README_en.md
- https://github.com/Ylarod/ddk/blob/8f7ccf83755992689a9da696f84c9c26710dec59/mapping.json
- https://github.com/Ylarod/ddk/blob/8f7ccf83755992689a9da696f84c9c26710dec59/docker/ddk-min/Dockerfile
- https://github.com/Ylarod/ddk/blob/8f7ccf83755992689a9da696f84c9c26710dec59/build/build-ddk.py
- https://github.com/longuirom/ddk-prebuilts/blob/main/src/src.android12-5.10.tar.zst
- https://github.com/longuirom/ddk-prebuilts/blob/main/kdir-min/kdir.android12-5.10.tar.zst


## 12. Independent MT6789 / Android 12-5.10 KMI cross-reference (itel RS4)

An independent public kernel project for itel RS4 (S666LN, MediaTek MT6789 / Helio G99) was reviewed as a cross-device reference, not as a substitute for LH7n evidence.

Its stock 5.10 branch documents:

- Google ACK base: `android12-5.10-lts`.
- Stock vendor module set: 198 `vendor_dlkm` modules.
- Stock module vermagic prefix: `5.10.237-android12-9-gf280f42a626b`.
- Required `module_layout` CRC: `0x7c24b32d`.
- The maintainer states the 198-module set is gated against each build's generated `vmlinux.symvers`; the project README reports all 198 matching for its tested builds.

This `module_layout` CRC is the same value independently observed in the LH7n vendor-module CRC sample already recorded in this repository. It is useful corroboration that these MT6789 devices share a common Android 12 / 5.10 KMI baseline at least for `module_layout`.

The RS4 source pin is `694b971462ebbf56801d9254362df6552e09c68f` on `android12-5.10-lts` (5.10.272), while the LH7n stock kernel is 5.10.209 and matches Google's May 2024 r4 commit. The devices and stock kernel revisions are not identical. A matching `module_layout` CRC does not establish that every imported symbol, export/provider, CFI type, or CRC matches between the two devices.

The RS4 repository's `lib/kmi_check.py` is a useful methodological reference: it compares every vendor module's `__versions` entries against a built `vmlinux.symvers`, separately checks module-to-module providers, and optionally asserts the vendor-module vermagic provenance and a boot-tested unresolved-export baseline. It also explicitly warns that a CRC gate cannot detect a stale vendor-module reference set unless provenance is checked.

The RS4 repository does not publish its generated `vmlinux.symvers` in the tracked source tree or release assets reviewed here. Therefore it provides a cross-device ABI clue and a validation methodology, but no direct missing V782 symbol table.

Sources:
- https://github.com/riza220201/itel-rs4-kernel/tree/5.10
- https://github.com/riza220201/itel-rs4-kernel/blob/5.10/device.conf
- https://github.com/riza220201/itel-rs4-kernel/blob/5.10/sources.lock
- https://github.com/riza220201/itel-rs4-kernel/blob/5.10/lib/kmi_check.py
- https://github.com/riza220201/itel-rs4-kernel/releases


## 13. Older official Google GKI 5.10.43 Module.symvers cross-check

A public Ethereal repository contains a complete 5.10.43 GKI `Module.symvers` with a machine-readable provenance record. It is an older generic Android 12 / 5.10 baseline, not the V782 r4 build.

Provenance from `kmod/prebuilt/android12-5.10/provenance.env`:

- KMI: `android12-5.10`.
- Google common source ref: `refs/heads/android12-5.10-m2107`.
- Source commit: `5b153f189546d4dc818931f58fd5b5d16f445d41`.
- Official GKI release: `5.10.43-android12-9-00592-g5b153f189546-ab7618735`.
- Official prebuilt build ID: `7618735`.
- Compiler: Android Clang `r416183b`, same compiler family recorded in the LH7n V782 stock config.
- The committed `Module.symvers` file has 5,317 unique symbol entries (Git blob `e7373fd8dc901ccb2d8a0eda1d19da7589738c69`).

### Comparison against LH7n stock vendor-module CRC observations

Compared this older generic GKI `Module.symvers` against the partial CRC observations reconstructed from 198 LH7n vendor_dlkm modules:

- 2,734 unique LH7n symbol/CRC observations.
- 1,446 symbol names also occur in the generic GKI `Module.symvers`.
- **All 1,446 overlapping CRCs match exactly; zero mismatches.**
- 1,288 observed symbol names are not in this generic kernel export table. Those names may be supplied by other vendor modules; the observation dataset does not identify their providers.

This is strong evidence that a large part of the LH7n vendor-module ABI uses the same generic Android 12 / 5.10 GKI CRC baseline. It is still an older 5.10.43 reference, not a complete V782 export table.

### Comparison against the generic KSUN v3.4.2 CI LKM imports

The same generic 5.10.43 `Module.symvers` was compared with the 243 unique undefined imports previously extracted from the generic KSUN CI LKM:

- 142/243 imports appear in this older generic `Module.symvers`.
- 101/243 do not appear in that older export table. Absence from this 5.10.43 file is not proof they are absent from the newer V782 kernel; some names may have been added later or be provided by modules.
- 114/243 imports also occur in the LH7n vendor-module CRC observation dataset. All 114 of those names are present in the generic `Module.symvers`, and all 114 CRCs match the observed LH7n CRC exactly.
- The generic KSUN LKM still has an empty `__versions` section, so there is no per-import CRC payload in that artifact to compare directly.

For context, the exact May 2024 r4 MTK KMI list has 2,802 names, of which 2,654 occur in this older generic `Module.symvers`; 148 r4 MTK names are absent from the older 5.10.43 table. The r4 Transsion list has 135 names, none of which occur in this older table. This confirms why the 5.10.43 table cannot be substituted for the newer r4 snapshot.

### Interpretation

The new cross-check improves confidence in the common GKI portion of the LH7n ABI: 1,446 observed LH7n vendor-module CRCs, including 114 symbols imported by the generic KSUN LKM, match the older official generic GKI table. It does **not** prove that the 129 other KSUN imports are exported by V782, that their provider/export types are acceptable, or that all CRCs match the exact V782 build. The exact generated V782 `abi_symbollist.raw`, `Module.symvers`, and `vmlinux` remain unavailable.

Source references:
- https://github.com/JavSaia/Ethereal/blob/ccc401ccb3ffa5f7671b850df6af0970e3f653b7/kmod/prebuilt/android12-5.10/Module.symvers
- https://github.com/JavSaia/Ethereal/blob/ccc401ccb3ffa5f7671b850df6af0970e3f653b7/kmod/prebuilt/android12-5.10/provenance.env
- https://github.com/JavSaia/Ethereal/blob/ccc401ccb3ffa5f7671b850df6af0970e3f653b7/kmod/prebuilt/android12-5.10/manifest.xml
- https://github.com/inzaahop-dot/pova5-kernelsu-research/blob/main/research-artifacts/LH7N_V782_VENDOR_MODULE_CRC_OBSERVATIONS.tsv


## 13. CRC cross-check against an independently recovered generic Android 12 / 5.10 GKI Module.symvers

A public Ethereal project publishes a complete generic Android 12 / 5.10 GKI `Module.symvers` and provenance for that exact file. This makes it possible to compare the CRC observations reconstructed from LH7n's 198 vendor_dlkm modules against an independently built kernel export table.

### Exact provenance of the comparison table

The Ethereal project's `kmod/prebuilt/android12-5.10/Module.symvers` is not from the LH7n May 2024 r4 kernel. Its recorded provenance is:

- Source ref: `android12-5.10-m2107`
- Source commit: `5b153f189546d4dc818931f58fd5b5d16f445d41`
- Source tree: `c435b348f7cc656b8f8bec02b5a9996a82997286`
- Official kernel release: `5.10.43-android12-9-00592-g5b153f189546-ab7618735`
- Prebuilt build ID: `7618735`
- Clang: `r416183b`, same compiler subtree family recorded by the V782 config.
- Module.symvers blob: `e7373fd8dc901ccb2d8a0eda1d19da7589738c69`, 5,317 vmlinux export records.
- Official ABI symvers: 5,313 vmlinux records.

This is an older 2021-era Android 12 / 5.10 GKI baseline, not the user's 2024 5.10.209 r4 kernel. Same compiler and GKI family do not imply identical exports or CRCs.

### Comparison against LH7n vendor-module observations

Compared the 2,734 unique symbol/CRC pairs observed in the 198 LH7n vendor_dlkm modules with the generic GKI `Module.symvers`:

- 1,446 pairs have an exact CRC match.
- 0 pairs have a CRC mismatch among the matched names.
- 1,288 observed names are absent from this older generic GKI symvers.
- The generic symvers file contains 5,317 vmlinux export records; the 1,446 matches are kernel-export records, not module-provider records.
- The `module_layout` CRC matches exactly: `0x7c24b32d`.

The same comparison against the published official ABI symvers gives 1,445 exact CRC matches, zero mismatches, and 1,289 names absent from that ABI subset. The one-record difference is expected because the official ABI list is a slightly smaller filtered set than the complete generic export table.

### Interpretation

This is meaningful corroboration that a substantial portion of the LH7n vendor-module CRC surface is consistent with a generic Android 12 / 5.10 GKI baseline, including the `module_layout` CRC. It is not a validation of the whole V782 ABI:

- the comparison baseline is 5.10.43 / build 7618735, not 5.10.209 / build 12029497;
- 1,288 LH7n-observed symbols are not present in the generic table and may be vendor additions, hooks, tracepoints, or symbols supplied elsewhere;
- matching CRCs on 1,446 observed imports do not prove that every symbol imported by KSUN is exported and available to a loadable module on V782;
- this does not recover the V782-generated `abi_symbollist.raw`, `Module.symvers`, or complete export/provider map.

This is a stronger cross-check than comparing only kernel version strings, but the KSUN LKM compatibility verdict remains unverified. No module was loaded and no device setting or partition was changed.

Source files:
- https://github.com/JavSaia/Ethereal/blob/ccc401ccb3ffa5f7671b850df6af0970e3f653b7/kmod/prebuilt/android12-5.10/provenance.env
- https://github.com/JavSaia/Ethereal/blob/ccc401ccb3ffa5f7671b850df6af0970e3f653b7/kmod/prebuilt/android12-5.10/manifest.xml
- https://github.com/JavSaia/Ethereal/blob/ccc401ccb3ffa5f7671b850df6af0970e3f653b7/kmod/prebuilt/android12-5.10/Module.symvers
- https://github.com/JavSaia/Ethereal/blob/ccc401ccb3ffa5f7671b850df6af0970e3f653b7/kmod/prebuilt/android12-5.10/official-abi.symvers
- https://github.com/inzaahop-dot/pova5-kernelsu-research/blob/main/research-artifacts/LH7N_V782_VENDOR_MODULE_CRC_OBSERVATIONS.tsv


## 14. Cross-check of LH7n vendor observations absent from the older generic GKI

The 1,288 LH7n-observed symbol names absent from the older 5.10.43 generic GKI `Module.symvers` were also compared with the exact May 2024 r4 base, MTK, and Transsion KMI allowlists.

Result:

- 9/1,288 names absent from the older generic GKI table do appear in the matched r4 KMI lists.
- 8 occur in the r4 MTK list:
  - `__tracepoint_android_rvh_after_enqueue_task`
  - `__tracepoint_android_vh_freq_qos_add_request`
  - `__tracepoint_android_vh_freq_qos_update_request`
  - `__tracepoint_android_vh_ipv6_gen_linklocal_addr`
  - `cpufreq_update_util_data`
  - `dev_set_mac_address`
  - `task_sched_runtime`
  - `usb_os_desc_prepare_interf_dir`
- 1 occurs in the r4 Transsion list:
  - `zero_pfn`
- 0 occur in the base AArch64 KMI list.

This is consistent with the older generic 5.10.43 baseline lacking some later or vendor-specific ABI entries that are explicitly allowlisted in the 2024 r4 snapshot. It also demonstrates why the older generic `Module.symvers` cannot be used as a completeness test for V782.

The remaining 1,279 names absent from that older generic table are not in those three r4 KMI lists either. They may include vendor-specific symbols, tracepoints, module-provided imports, or other non-GKI interfaces; their provider/export status on V782 remains unresolved.

This comparison still uses reconstructed imports from LH7n vendor modules and upstream r4 allowlists. It does not expose the device-generated `abi_symbollist.raw` or the installed kernel's complete export/CRC table.
