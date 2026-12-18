# Chihiro lineage and KernelSU Next audit

Audit date: 2026-12-15

## Confirmed LH7n targeting

The README in `MillenniumOSS/android_device_millennium_common-kernel` (branch `seventeen`, blob `2d84fb7e1ea004ca14076ef9696b02b4f4d6bdbe`) explicitly says:

- `chihiro/Image.gz` is built from Chihiro source.
- It identifies the source as `MillenniumOSS/android_kernel_common_android12-5.10`, branch `chihiro-rebase`.
- Chihiro is intended for devices that cannot handle MGLRU and explicitly lists LH7n, LG7n, X678B and CK7n.
- Yuuka is described as picky and confirmed stable only on LG8n.

Source: https://github.com/MillenniumOSS/android_device_millennium_common-kernel/blob/seventeen/README.md

This is direct project documentation that Chihiro is a common GKI kernel lineage used for LH7n community-ROM builds. It is not a statement that the image is compatible with stock HiOS V782.

## Branch/version distinction

The older source repository `MillenniumOSS/android_kernel_common_android12-5.10` has multiple Chihiro branches:

| Branch | Makefile SUBLEVEL | Result |
|---|---:|---|
| chihiro-rebase | 257 | Linux 5.10.257 |
| chihiro-main | 260 | Linux 5.10.260 |

The common-prebuilt README still points to `chihiro-rebase`, so it documents an older lineage reference. Do not describe that README as proving that every currently published Chihiro prebuilt was built from that branch.

A separate, newer repository exists: `MillenniumOSS/android_kernel_common_millennium_android12-5.10`. Earlier prebuilt commit-history inspection pinned newer Chihiro prebuilts to commits on its `chihiro-main` branch, with a reported 5.10.275 base. This is a separate repository from `android_kernel_common_android12-5.10`; branch names must not be conflated across the two repositories.

## KernelSU Next evidence

Read-only checks against `MillenniumOSS/android_kernel_common_android12-5.10`:

- GitHub code search for `CONFIG_KSU` returned no indexed matches.
- GitHub commit search for `KernelSU` and `KernelSU Next` returned no matching commits.
- No direct KSUN integration was verified in the inspected Chihiro branches.

These negative search results are not proof that no external build-time patch or unindexed integration exists. They only mean the public indexed source evidence inspected here does not demonstrate built-in KSUN integration.

## Implications for POVA 5

1. Chihiro is the strongest direct Millennium community-ROM reference for LH7n discovered in this pass.
2. The public Chihiro source branches checked are newer than the phone's stock 5.10.209 kernel.
3. Chihiro's KPROBES/MODULES/MODVERSIONS configuration is relevant to KSUN feasibility, but does not establish KSUN integration or stock vendor-module KMI compatibility.
4. The user's stock V782 Module.symvers/exported symbol CRCs and exact vendor-module ABI requirements remain unavailable.
5. The common GKI image, LH7n DTB/DTBO and Transsion vendor modules are separate build inputs. A Chihiro community-ROM configuration is not a drop-in stock HiOS kernel replacement.

## Safe research status

Static repository and text-file inspection only. No kernel build was triggered; no image was downloaded, modified, repacked, booted or flashed.


## Built-in KernelSU Next integration feasibility (2026-12-16)

### Official integration model

The current KernelSU Next documentation for non-GKI kernels describes two integration modes: kprobe-based integration and manual source patching. The kprobe-based path adds the KSUN source tree, then requires the kernel configuration to enable:

- `CONFIG_KPROBES=y`
- `CONFIG_KPROBE_EVENTS=y`
- `CONFIG_KSU_KPROBE_HOOKS=y`
- `CONFIG_KSU=y`

The current KernelSU Next `kernel/Kconfig` defines `CONFIG_KSU` as a tristate and declares `depends on KPROBES && EXT4_FS`; its help text says EXT4 is required for `ext4_unregister_sysfs`. The documented source integration is not merely dropping a standalone LKM into the device: the KSUN source and its build/config integration must be part of the kernel build.

Official references:
- https://github.com/KernelSU-Next/webpage/blob/main/docs/pages/how-to-integrate-for-non-gki.md
- https://github.com/KernelSU-Next/KernelSU-Next/blob/dev/kernel/Kconfig

### Chihiro defconfig comparison

Fetched directly from `MillenniumOSS/android_kernel_common_android12-5.10`, branch `chihiro-rebase`:

- `CONFIG_KPROBES=y` — present.
- `CONFIG_EXT4_FS=y` — present.
- `CONFIG_MODULES=y` — present.
- `CONFIG_MODVERSIONS=y` — present.
- Explicit `CONFIG_KPROBE_EVENTS=y` — not present in the fetched defconfig text.
- `CONFIG_KSU_KPROBE_HOOKS=y` — not present in the fetched defconfig text.
- `CONFIG_KSU=y` — not present; no KSUN integration was demonstrated in this branch by the inspected config.

Absence from a defconfig is not proof that a symbol cannot become enabled through Kconfig defaults, dependencies, or fragments. The final generated `.config` and the actual KSUN-integrated build tree would be needed to confirm the effective values.

### Why built-in KSUN changes the earlier symbol analysis

The previous LKM comparison concerned an external `kernelsu.ko` with many undefined references. When KSUN is built into the kernel (`CONFIG_KSU=y`), its code is linked as part of the kernel image; its internal references do not need to be exported through `__ksymtab` for a separate module to resolve them. Therefore, the earlier list of 104 symbols outside the inspected Chihiro ABI lists is not, by itself, a blocker for a built-in KSUN integration.

This does **not** solve the separate compatibility problem for the existing Transsion/MediaTek vendor modules. Those modules remain external modules and still depend on the target kernel's actual exported symbols, CRCs, configuration and vendor ABI. Nor does built-in KSUN prove that Chihiro's kernel image, DTB/DTBO, ramdisk or vendor modules are compatible with stock HiOS V782.

### Updated assessment

| Check | Result |
|---|---|
| KSUN Kconfig prerequisites visible in Chihiro defconfig | KPROBES and EXT4_FS present |
| KSUN source integration in inspected Chihiro branch | Not yet demonstrated |
| KPROBE_EVENTS effective final value | Unknown |
| KSU_KPROBE_HOOKS effective final value | Unknown |
| Built-in KSUN avoids external KSUN LKM symbol-export requirement | Yes, in principle |
| Stock V782 vendor-module ABI compatibility | Still unverified |
| Chihiro boot compatibility with stock HiOS V782 | Not established |

**Conclusion:** Chihiro + built-in KernelSU Next is a technically plausible source-integration research path and is more appropriate to investigate than trying to force the generic external KSUN LKM through the incomplete export/KMI evidence. It is not a ready kernel or a validated stock-firmware replacement. Next research should inspect the exact KSUN setup/integration changes and determine whether the Chihiro source branch can be built reproducibly with them, while keeping stock vendor-module ABI and device boot integration as separate unresolved gates.

No kernel build, image modification, module loading, booting or flashing was performed.


### Integration-script inspection (2026-12-16)

The current `KernelSU-Next/KernelSU-Next` `dev` branch `kernel/setup.sh` was inspected directly. It performs source-tree integration by:

1. locating the kernel's `drivers/` directory;
2. cloning/updating the KernelSU-Next source tree;
3. creating `drivers/kernelsu` as a symlink to the KSUN `kernel/` directory;
4. adding `obj-$(CONFIG_KSU) += kernelsu/` to `drivers/Makefile`;
5. adding `source "drivers/kernelsu/Kconfig"` to `drivers/Kconfig`.

This confirms the intended integration is a source/build-system change. It is not equivalent to loading the external KSUN LKM that was analyzed earlier. The setup script also changes the kernel source tree, so this audit records its behavior only; it was not run against Chihiro.

A documentation/source discrepancy was also identified:

- The current non-GKI KSUN documentation lists `CONFIG_KPROBES=y`, `CONFIG_KPROBE_EVENTS=y`, `CONFIG_KSU_KPROBE_HOOKS=y`, and `CONFIG_KSU=y`.
- The inspected `dev` branch `kernel/Kconfig` defines `CONFIG_KSU` with `depends on KPROBES && EXT4_FS`, but does not define `KSU_KPROBE_HOOKS` in that file.
- Repository code search did not locate `KSU_KPROBE_HOOKS` or `KPROBE_EVENTS` in the inspected source index.

Therefore, do not blindly copy the documentation's full config list into Chihiro. The docs and source branch may refer to different revisions/integration modes. Before treating any config fragment as authoritative, pin one KSUN commit/tag and check its actual Kconfig definitions and setup script together. The minimum facts verified for the inspected `dev` source are the `KPROBES` and `EXT4_FS` Kconfig dependencies for `CONFIG_KSU`.

References:
- https://github.com/KernelSU-Next/KernelSU-Next/blob/dev/kernel/setup.sh
- https://github.com/KernelSU-Next/KernelSU-Next/blob/dev/kernel/Kconfig
- https://github.com/KernelSU-Next/webpage/blob/main/docs/pages/how-to-integrate-for-non-gki.md



### Chihiro build-system readiness check (2026-12-16)

The target `chihiro-rebase` branch files were fetched directly:

- `drivers/Makefile` — no existing `kernelsu` or `CONFIG_KSU` entry.
- `drivers/Kconfig` — no existing `kernelsu` Kconfig source entry.

This means the two insertion points used by the inspected KSUN setup script are not already occupied by an obvious KSUN integration in these files. It does not prove that the entire Chihiro tree has no out-of-tree patch or submodule; it only records the contents of these two fetched files.

The inspected KSUN `kernel/Kconfig` sets `default y` for `CONFIG_KSU`, with dependencies `KPROBES && EXT4_FS`. Since both dependencies are explicitly enabled in Chihiro's fetched `gki_defconfig`, the Kconfig default suggests `CONFIG_KSU` would resolve to enabled after the KSUN Kconfig is added, unless another fragment or configuration override changes it. This remains a predicted Kconfig result, not a verified final `.config`.

### Research checkpoint

At source-structure level, the Chihiro branch appears to have the expected insertion points and the two explicit Kconfig prerequisites for the current KSUN source. The remaining source-integration uncertainties are revision pinning, any required hooks/config differences between the documentation and source, and a reproducible final config/build. Separately, the much larger device integration gate remains unresolved: stock V782 vendor-module ABI, DTB/DTBO, ramdisk and boot layout.



## Stock V782 + KernelSU LKM route (2026-12-16)

### Official LKM model

Current official KernelSU installation documentation states that since KernelSU v3.0, official releases use LKM artifacts; ready-to-flash GKI image distribution is discontinued. In LKM mode, the device's existing kernel is retained and the module is loaded into it. The boot patching process injects the required early-boot integration into the appropriate boot image ramdisk and includes the LKM; it does not make an incompatible module compatible with the running kernel.

Official documentation:
- https://kernelsu.org/guide/installation.html
- https://github.com/tiann/KernelSU/blob/main/userspace/ksud/src/boot_patch.rs

### Device KMI

The known stock release string is `5.10.209-android12-9`. Under the documented GKI naming convention, the KMI tuple is `5.10-android12-9`; the sublevel `209` is not part of the KMI. This is a useful compatibility identifier, but a matching KMI label alone does not prove that a particular third-party LKM's complete symbol requirements and CRCs match this vendor kernel.

### Existing module investigation remains relevant, but is not conclusive

The previously inspected file `aarch64_android12-5.10_kernelsu.ko` had 231 unique undefined references. Earlier checks found 90 GLOBAL symbols not present in the inspected ABI lists, while all 104 symbols remaining after the ABI-list comparison were visible by name in stock `/proc/kallsyms`. Only 21 had corresponding visible `__ksymtab`/ `__ksymtab_gpl` names in that view. These observations raise a real compatibility concern, but do not constitute a complete export/CRC audit: `/proc/kallsyms` is not a substitute for the exact stock build's `Module.symvers`, and the tested file must be confirmed as the exact LKM artifact intended for the selected KernelSU/KernelSU Next version.

Therefore, do not treat the earlier 90-symbol result as definitive proof that every LKM route is impossible. It is a reason to identify and statically audit the exact module that the manager/patcher would embed.

### Boot-image target is not assumed from Android version alone

Official documentation says to patch the partition containing the generic ramdisk: `init_boot` on devices that use a separate `init_boot`, otherwise `boot`. Android 14 alone is not sufficient evidence to select the partition. The LH7n V782 partition layout and the actual image's ramdisk structure must be confirmed from the matching firmware before any patching plan is considered. No partition write or patch was performed.

### Community evidence: Mahiru is a separate kernel route

The POVA 5 Telegram update feed and 4PDA thread contain Mahiru releases described as KernelSU Next + SusFS builds and list LH7n among tested devices. This is evidence for the custom-kernel route on LH7n, not evidence that the same build or its LKM artifact works on the stock V782 kernel. Example references:
- https://t.me/s/pova5series?q=%23Kernel
- https://4pda.to/forum/index.php?showtopic=1081529&st=5820

### Updated assessment

| Route | Current assessment |
|---|---|
| Stock V782 + official KernelSU LKM | Valid route in principle; exact module/KMI/export compatibility still unverified |
| Stock V782 + previously inspected generic KSUN `.ko` | Concerning symbol evidence; not confirmed compatible |
| Mahiru KSUN + SusFS custom kernel | Community reports list LH7n as tested; does not establish stock V782 compatibility |
| Chihiro + built-in KSUN | Plausible source-integration research route; not a ready stock replacement |

**Conclusion:** Keep the stock-V782 LKM route open. It may be simpler than replacing the kernel, but the next decisive research item is to identify the exact LKM binary packaged by the intended manager/version and audit its undefined symbols and CRC expectations against the stock V782 kernel's actual exports. The current evidence is insufficient to recommend patching or installing it. Separately, confirm whether the relevant ramdisk is in `boot` or `init_boot`; do not infer this from Android 14.

No image was patched, no module was loaded, and no partition was written.


## Exact KSUN LKM artifact identity and current CI build (2026-12-16)

### Confirmed identity of the previously examined module

The official KernelSU-Next GitHub release API for tag `v3.4.2` lists the asset:

- `aarch64_android12-5.10_kernelsu.ko`
- SHA-256: `9978f9f6b791d9cae8ccab204b4084bb5f5cda5e7641c01809429a93f046a970`
- Size: 481,672 bytes
- Published: 2026-10-13

This SHA-256 exactly matches the module previously inspected in this project. Thus, the analyzed file is confirmed to be byte-for-byte the official KernelSU-Next v3.4.2 release asset, not an unrelated third-party repack. This confirms provenance, **not device compatibility**.

Release page:
- https://github.com/KernelSU-Next/KernelSU-Next/releases/tag/v3.4.2

### Newer CI artifacts exist for the same KMI family

The public Actions artifacts API for the KernelSU-Next repository lists artifacts from the `dev` branch commit `27f6c02a92446178d48e685abb76899e4be0562d`, created 2026-12-15:

| Artifact | Size | SHA-256 | Meaning |
|---|---:|---|---|
| `aarch64-android12-5.10-ksu-lkm` | 132,936 bytes | `e523fd2795ca295d188962621ad5935bdd2d9206ad40bceb57507b3183439db4` | KSUN LKM |
| `aarch64-android12-5.10-susfs-lkm` | 258,769 bytes | `20419d7d2743941dc94ec446c02ef19b1f7b319fe67b00160900de880b47a753` | Separate SusFS guard LKM |

These are two separate modules, not one combined KSUN+SusFS module. They are transient CI artifacts with an expiry date of 2027-03-15, not tagged stable release assets.

Workflow sources inspected at commit `27f6c02a92446178d48e685abb76899e4be0562d`:
- `.github/workflows/build-lkm.yml` includes the `android12-5.10` KMI in its build matrix.
- `.github/workflows/ddk-lkm-ksu.yml` builds with `CONFIG_KSU=m` inside a generic DDK container selected by KMI and uploads `kernelsu.ko`.
- `.github/workflows/ddk-lkm-susfs.yml` builds `susfs_guard_lkm.ko` against the DDK `KDIR` for the same KMI and uploads it separately.

This explains why the module filename is KMI-family-specific rather than device-model-specific. The pipeline builds against the generic DDK environment for `android12-5.10`; it does not compile against the exact TECNO V782 kernel build tree or its vendor symbol table.

### Consequences for the V782 assessment

1. The earlier undefined-symbol audit applies to the exact official v3.4.2 KSUN LKM asset.
2. The newer 2026-12-15 CI artifact is a distinct binary and must not be assumed to have the same undefined-symbol set or hash as v3.4.2.
3. The presence of an `android12-5.10` artifact means the upstream project targets that KMI family, but does not prove that every vendor kernel reporting `5.10.209-android12-9` exposes the exact required symbols and CRCs.
4. SusFS is packaged as a separate `susfs_guard_lkm.ko`; its compatibility must be audited independently. Do not assume that the KSUN module's symbol result also applies to SusFS.
5. The latest CI workflow uses `CONFIG_KSU=m` and a KMI-selected DDK container. It does not provide evidence that this binary is safe or compatible on LH7n V782 without checking its actual ELF undefined symbols, version metadata and the target kernel's exports/CRCs.

### Updated conclusion

The stock V782 + LKM path remains plausible in principle, and the previous module's official provenance is now confirmed. However, the exact v3.4.2 module still has unresolved symbol/export compatibility concerns. A newer KSUN LKM and a separate SusFS LKM were built by upstream CI on 2026-12-15 for the `android12-5.10` KMI family, but their existence alone does not close those concerns.

The next static-analysis target is the newer KSUN CI binary and the separate SusFS binary: compare their ELF undefined-symbol sets and version sections against the already analyzed v3.4.2 asset, then determine whether any trustworthy stock V782 export/CRC table is available. No artifact was installed or loaded, and no boot image or partition was changed.


### Static inspection of the 2026-12-15 KSUN CI binary (2026-12-16)

The Actions artifact `aarch64-android12-5.10-ksu-lkm` (artifact ID `16909075127`) was downloaded for static inspection only. Its ZIP contains one file, `android12-5.10_kernelsu.ko` (566,248 bytes).

Observed ELF metadata:

- ELF64, relocatable object, AArch64.
- SHA-256 of extracted `.ko`: `ddf044697c700ab94b245c7a9a3d51094d4465ad84aa4dae4a080824fc886e11`.
- `vermagic=5.10.252-dirty SMP preempt mod_unload modversions aarch64`.
- `__versions` section exists but has size 0 in the inspected ELF.
- 243 unique GLOBAL undefined symbols were found by `readelf -Ws`.

Comparison with the previous v3.4.2 audit:

- v3.4.2 official release asset: 231 unique undefined symbols (from the earlier audit); its SHA-256 is confirmed separately above.
- 2026-12-15 dev CI binary: 243 unique GLOBAL undefined symbols.
- A preliminary hand-transcribed comparison against the earlier 104-symbol ABI-outside list contained a symbol-name transcription error. The exact overlap count is therefore unverified and must be recomputed from the canonical saved `remaining_symbols.txt` before making a numeric claim.

### Important vermagic/KMI distinction

The new artifact is built and named for the generic KMI family `android12-5.10`, but its embedded vermagic string is `5.10.252-dirty`. The known stock V782 kernel release is `5.10.209-android12-9` (KMI label `5.10-android12-9`). The KMI-family label and the embedded vermagic are different kinds of identifiers. This discrepancy must be checked against the actual KernelSU LKM loader path and the target kernel's module-loading behavior; it is a compatibility warning, not by itself a final verdict. The empty `__versions` section is another item requiring explanation given the stock config's `CONFIG_MODVERSIONS=y`.

### Updated result

The newer upstream CI KSUN module is not a drop-in proof of V782 compatibility. It has a different hash and a larger undefined-symbol set than the v3.4.2 release asset, retains most of the previously concerning ABI-outside symbols, and exposes a vermagic/target-release difference. The next decisive evidence would be the exact stock V782 module export/CRC metadata and a source-level explanation of how the official LKM loader handles KMI and vermagic for this artifact. Do not attempt to load either module on the phone as a test.

The artifact was inspected offline; no module was loaded and no device image or partition was modified.


### Critical loader discovery: KSUN has its own kallsyms-based module loader (2026-12-16)

Inspection of the pinned upstream `dev` source at commit `27f6c02a92446178d48e685abb76899e4be0562d` found a mechanism that materially changes how the earlier export-table results should be interpreted.

Files inspected:
- `userspace/ksuinit/src/init.rs`
- `userspace/ksuinit/src/lib.rs`
- `kernel/preinit/runner/runner.c`
- `userspace/ksud/src/debug.rs`
- `kernel/supercall/supercall.c`

Verified behavior in `userspace/ksuinit`:

1. During early init, `init.rs` checks whether KernelSU is already loaded; otherwise it reads `/kernelsu.ko` and calls `ksuinit::load_module()`.
2. `load_module()` uses `resolve_kallsyms()` as its symbol resolver.
3. `resolve_kallsyms()` enumerates `/proc/kallsyms`, maps undefined ELF symbol names to kernel addresses, and returns those addresses.
4. `load_module_with_resolver()` rewrites each resolved undefined symbol's ELF entry to `SHN_ABS` with the resolved address before calling the kernel `init_module` syscall. Symbols not found are left undefined for the kernel's normal exported-symbol resolution.
5. If the first `init_module` attempt fails specifically because of a vermagic mismatch, `ksuinit` reads the kernel log, extracts the required vermagic, rewrites the module's `.modinfo` vermagic value, and retries once.

This means the earlier observation that many symbols are absent from visible `__ksymtab` exports is **not by itself a blocker** for the official KSUN LKM loader. KSUN's own loader can bind non-exported symbols by their `/proc/kallsyms` addresses before module insertion. It also has an explicit vermagic-mismatch retry path, so the inspected CI artifact's `5.10.252-dirty` vermagic versus stock `5.10.209-android12-9` is not automatically fatal.

Important limits:

- The previous stock check proved that the 104 names in the earlier ABI-outside list appeared in `/proc/kallsyms`; it did **not** prove their addresses were non-zero or that all 243 undefined symbols in the newer CI binary are present.
- Any undefined symbol not found by the resolver remains dependent on the kernel's normal exported-symbol path and may still fail.
- The loader's vermagic retry does not establish compatibility of kernel data structures, function signatures, vendor ABI, or runtime behavior.
- The empty `__versions` section remains an observation to understand in context; it should not be treated as a definitive rejection before accounting for the loader's pre-binding of symbols.
- The separate preinit runner can also bind symbols for later modules through the KSU driver ioctl, but that path requires the KSU driver to be available; it is distinct from the initial `/kernelsu.ko` bootstrap path.

### Updated assessment

The LKM route is now more plausible than the earlier export-only audit suggested. The correct decisive test is a static name-and-address coverage check for **all 243 undefined symbols** in the exact CI module against the stock V782 `/proc/kallsyms`, including a count of non-zero addresses, plus confirmation of any names left unresolved. This remains a read-only compatibility investigation; do not test by loading the module on the phone.

Upstream source references:
- https://github.com/KernelSU-Next/KernelSU-Next/blob/27f6c02a92446178d48e685abb76899e4be0562d/userspace/ksuinit/src/init.rs
- https://github.com/KernelSU-Next/KernelSU-Next/blob/27f6c02a92446178d48e685abb76899e4be0562d/userspace/ksuinit/src/lib.rs
- https://github.com/KernelSU-Next/KernelSU-Next/blob/27f6c02a92446178d48e685abb76899e4be0562d/kernel/preinit/runner/runner.c
- https://github.com/KernelSU-Next/KernelSU-Next/blob/27f6c02a92446178d48e685abb76899e4be0562d/userspace/ksud/src/debug.rs


## 2026-12-17 — Exact LH7n vendor-module set cross-checked against Millennium assets

This is a stronger device-specific result than matching filenames alone.

### Device-tree wiring

The MillenniumOSS/android_device_tecno_LH7n device tree was inspected on branches lineage-23.2, lineage-24.0, axion-16.2 and pixelos-16.2. The relevant kernel wiring is consistent:

- LOCAL_KERNEL points to device/millennium/common-kernel/chihiro/Image.gz.
- Boot header version is 4 and BOARD_USES_GENERIC_KERNEL_IMAGE is true.
- DTBO is separate and DTB is included in boot; DTB/DTBO assets come from the separate LH7n kernel-assets repository.
- Ramdisk modules come from its ramdisk directory; vendor modules come from vendor_dlkm.
- TARGET_KERNEL_SOURCE points to the common kernel-headers tree; platform is mt6789.

The common-kernel README on branch seventeen explicitly identifies Chihiro as built from android_kernel_common_android12-5.10/chihiro-rebase and intended for devices including LH7n. This is evidence of a real community-ROM build path for LH7n, not evidence that the same image is a drop-in replacement for stock HiOS.

### Exact vendor_dlkm load-list match

Compared the stock /lh7n/v782report.txt modules.load section with MillenniumOSS/android_device_tecno_LH7n-kernel, branch sixteen-mck, file vendor_dlkm/modules.load (Git blob 4a744e893634ee13561050d20743afc27b43dc4d).

Result: 177 of 177 module names match, in the same order; zero additions and zero omissions.

This strongly indicates that the device-specific vendor_dlkm asset set was assembled around the same LH7n stock module inventory. It does not prove that every binary is byte-identical or that every module import CRC matches Chihiro.

### Binary-level spot checks

Four actual ELF modules were fetched from the MillenniumOSS sixteen-mck branch and inspected without loading them:

| Module | File size | Git blob SHA | vermagic release | __versions |
|---|---:|---|---|---|
| board_temp.ko | 23,904 bytes | 74b26a8d71549c2d86535623df06d902651f6363 | 5.10.209-android12-9-03722-g174995868616-dirty | Present |
| mali_kbase_mt6789.ko | 1,671,480 bytes | 55e83df1cbf9da5a7a0385e89d50553e4504f2da | same | Present |
| fpsgo.ko | 65,984 bytes | f3f155bb337020e595c98ae1b0a612d431f14ba7 | same | Present |
| cpufreq_sugov_ext.ko | 99,304 bytes | 3cc772bb4425a33567fe3244cccd175d25293d95 | same | Present |

The four sizes exactly match the corresponding entries in the user's stock V782 v782report.txt. Each inspected module contains a __versions section. Each has module_layout CRC 0x7c24b32d, matching the previously recorded stock LH7n module-layout CRC.

This is strong evidence that the Millennium device-specific repository carries the same stock-generation vendor-module set. It still does not replace a full per-symbol CRC comparison against Chihiro's actual kernel exports.

### Important kernel-loader detail: 5.10.209 versus 5.10.257

The Chihiro chihiro-rebase source's own kernel/module.c was inspected (blob 8b4c0cbccfa80e7c838b95b9cb0285536e470cff). When a module has version CRCs, its same_magic() implementation skips the first space-delimited kernel-release token and compares the remaining vermagic flags. It then validates module_layout and each imported symbol's CRC.

Therefore, the 5.10.209 versus 5.10.257 release-prefix difference is not automatically fatal for a module that contains __versions. The actual CRCs and remaining vermagic flags still have to match.

The four sample modules have the expected SMP preempt mod_unload modversions aarch64 suffix and contain __versions. Their matching module_layout CRC is encouraging, but a matching module_layout CRC alone does not prove that every imported symbol CRC matches the Chihiro kernel.

AOSP's GKI documentation defines KMI stability within the same LTS/Android KMI generation and requires vendor modules and the GKI kernel to work together:
- https://source.android.com/docs/core/architecture/kernel/stable-kmi
- https://source.android.com/docs/core/architecture/kernel/gki-versioning

### Chihiro source and pinned KSUN integration readiness

The source branch selected by the Chihiro README is chihiro-rebase:
- Makefile blob b1c7ceef3edc11bcbe846c424922a669428e27ef reports Linux 5.10.257.
- gki_defconfig blob a7c370a2c85a374098c8f2803302ed60c90e6018 enables KPROBES, MODULES, MODULE_UNLOAD, MODVERSIONS, EXT4_FS, Full LTO and CFI.
- drivers/Makefile blob 5762280377186c47739ed9da226022b061658895 has no existing KSUN entry.
- drivers/Kconfig blob dcecc9f6e33f78de53cf18655624b27d2abe76c4 has no existing KSUN source entry.

Pinned KernelSU-Next revision 27f6c02a92446178d48e685abb76899e4be0562d was rechecked:
- Its kernel/Kconfig blob 88e228117f102e86708efbab11629f552671557c declares CONFIG_KSU with depends on KPROBES && EXT4_FS and default y.
- Its kernel/setup.sh blob 292e2c022e5cbe7515811fc9b9007918c6ef1c95 uses the expected symlink plus Makefile/Kconfig integration.

Therefore the existing pinned source-integration script and minimal config fragment are structurally suitable to test against a clean Chihiro source checkout. They have not yet been run against a full Chihiro worktree, and no Chihiro build has been produced.

### Hard gates still open

1. Obtain Chihiro's actual generated Module.symvers or equivalent ABI/CRC artifact for the exact prebuilt kernel revision used by the LH7n ROM tree.
2. Compare every imported symbol CRC for the full stock vendor-module set, not just module_layout.
3. Confirm the exact Chihiro prebuilt Image.gz commit/revision paired with the sixteen-mck DTB/DTBO and module assets.
4. Integrate the pinned KSUN source into a disposable Chihiro source worktree and verify the resolved final .config.
5. Only after reproducible build and static ABI checks, consider a separate, carefully reviewed device-validation plan. This report does not authorize flashing or replacing the current HiOS kernel.

### Updated assessment

Chihiro is now the strongest device-specific custom-kernel research path: its official device tree selects it for LH7n, its vendor_dlkm load list exactly matches the stock V782 list, and sampled vendor modules retain the stock 5.10.209 vermagic and module_layout CRC. The kernel loader's own MODVERSIONS logic explains how a newer 5.10 sublevel can still be compatible when all required CRCs match.

The remaining unknown is decisive: the complete stock vendor-module CRC set has not yet been compared with the exact Chihiro kernel's exports. Project status remains research-only. No module was loaded, no kernel was built, and no device partition was changed during this audit.

## 2026-12-18 — KMI list scope review

The selected Chihiro branch's `build.config.gki.aarch64` was inspected. It sets:
- `ABI_DEFINITION=android/abi_gki_aarch64.xml`
- `KMI_SYMBOL_LIST=android/abi_gki_aarch64`
- `KMI_ENFORCED=1`
- `TRIM_NONLISTED_KMI=1`
- `KMI_SYMBOL_LIST_STRICT_MODE=1`

It additionally references the following list files (among others): `android/abi_gki_aarch64_generic`, `android/abi_gki_aarch64_mtk`, `android/abi_gki_aarch64_transsion`, `android/abi_gki_aarch64_arg`, and `android/abi_gki_aarch64_type_visibility`.

Fetched list sizes at the selected `chihiro-rebase` ref:
| List | Lines | Blob |
|---|---:|---|
| `abi_gki_aarch64` | 5 | `57914f291962e4b51885ee2cf3f3e449764a034f` |
| `abi_gki_aarch64_core` | 10 | `a2444513ad177bbe4e06a2b2d27c3464a06c2a49` |
| `abi_gki_aarch64_generic` | 2,319 | `f0808ba8372e8d33d85edc64f44901b183eeb2a1` |
| `abi_gki_aarch64_mtk` | 3,360 | `4accdf1c433f5d870311d3b8ebdd99a853d0e5d8` |
| `abi_gki_aarch64_transsion` | 143 | `d8f080416a6365fd44f70db165232bc1bd8339c4` |
| `abi_gki_aarch64_arg` | 2,593 | `2157227b63197c147a0c946e9f4669d091c7155d` |
| `abi_gki_aarch64_type_visibility` | 7 | `97a077fdf46e7fefacfe07e7261ceb0c07c18d08` |

This confirms that the earlier import-name comparison against only the base, MTK and Transsion lists was incomplete: the full build configuration includes additional lists and enforcement settings. These ABI lists describe exported KMI symbol membership; they are **not a substitute for the exact built kernel's Module.symvers / CRC map**.

A repository code search for `Module.symvers` did not surface a checked-in artifact. No exact Chihiro-build `Module.symvers`, complete exported CRC map, or verified ABI dump has been obtained in this pass. Consequently, per-import CRC compatibility remains **UNKNOWN**. Do not interpret a symbol's presence in a KMI list as proof that its CRC matches the LH7n vendor module.

### Updated gate decision

- Device identity preflight: implemented as a read-only script; not yet executed on the phone.
- KMI list scope: inspected; full symbol-list union is broader than the first pass.
- Exact per-symbol CRC validation: **BLOCKED / NOT PROVEN**.
- Chihiro 5.10.257 versus stock V782 5.10.209: still requires exact build/ABI evidence; release-number difference alone is not the whole ABI verdict.
- Install/flash decision: **NO-GO** until exact candidate image provenance and complete imported-symbol CRC checks are available.


## 2026-12-18 — Chihiro ABI XML versus real LH7n vendor-module CRCs

### ABI source discovered

The selected Chihiro source branch `MillenniumOSS/android_kernel_common_android12-5.10:chihiro-rebase` contains `android/abi_gki_aarch64.xml` (12,871,594 characters), with 7,298 unique exported ELF symbol records and CRC values. Its `module_layout` CRC is `0x7c24b32d`, equal to the value recorded in all four sampled LH7n vendor modules.

The branch's `build.config.gki.aarch64` also makes the KMI scope explicit:
- `ABI_DEFINITION=android/abi_gki_aarch64.xml`
- `KMI_SYMBOL_LIST=android/abi_gki_aarch64`
- `ADDITIONAL_KMI_SYMBOL_LISTS` includes the generic, MediaTek and Transsion lists plus other device-family lists.
- `TRIM_NONLISTED_KMI=1`, `KMI_SYMBOL_LIST_STRICT_MODE=1`, and `KMI_ENFORCED=1`.

This means the ABI XML is useful evidence for the Chihiro GKI-exported symbol CRCs, but it is not a complete list of symbols exported by all device/vendor modules.

### Exact __versions comparison on four modules

The four ELF files from `MillenniumOSS/android_device_tecno_LH7n-kernel:sixteen-mck` were parsed using their actual 64-bit `struct modversion_info` entries (8-byte CRC followed by the symbol name). Each module's imported-symbol CRCs were compared against the CRCs in Chihiro's ABI XML:

| Module | __versions entries | Symbols present in Chihiro ABI XML | CRC mismatches among those present | Symbols not in GKI ABI XML |
|---|---:|---:|---:|---:|
| `board_temp.ko` | 21 | 21 | 0 | 0 |
| `mali_kbase_mt6789.ko` | 386 | 341 | 0 | 45 |
| `fpsgo.ko` | 58 | 9 | 0 | 49 |
| `cpufreq_sugov_ext.ko` | 107 | 106 | 0 | 1 |

All four have `module_layout=0x7c24b32d`. All 477 imported-symbol entries that could be compared directly against the ABI XML have matching CRCs; no mismatches were found. The total 572 imported entries comprise 21 + 386 + 58 + 107.

The symbols absent from the GKI ABI XML are not automatically failures. Several are MediaTek/Transsion-specific or appear to be provided by other vendor modules (for example GPU GED/GPU frequency and FPSGO-related interfaces). Their provider and CRC must be resolved from the complete Chihiro/vendor module export set or exact `Module.symvers`; until then these entries remain UNKNOWN.

### What this proves and what it does not

**Proven:** for these four actual LH7n vendor modules, every imported symbol that is represented in Chihiro's published GKI ABI XML has an identical CRC. The common `module_layout` CRC also matches.

**Not proven:** all imports in these four modules, all imports in the other 173 modules, exact vendor-module provider CRCs, the precise Image.gz/DTB/DTBO/module bundle pairing, or successful runtime loading. This is a strong partial ABI match, not a complete compatibility certificate.

### Updated decision

The 5.10.209 versus 5.10.257 difference remains a version-prefix difference that must be evaluated through the loader's MODVERSIONS checks, not ignored. The available evidence now supports continued Chihiro ABI investigation, but **NO-GO remains in force for installing or flashing** until every required vendor import is resolved and exact prebuilt provenance is pinned.

Read-only source and ELF inspection only; no modules were loaded, no kernel was built, and no device partitions were modified.


## 2026-12-18 correction — exact current Chihiro prebuilt provenance (supersedes 5.10.257 as the active target)

A later inspection of the actual common-kernel prebuilt history identified the exact source commit used for the currently published `chihiro/Image.gz`:

- Common prebuilt repository: `MillenniumOSS/android_device_millennium_common-kernel`
- Prebuilt update commit: `992ccd685dcec356a3348e22b679750dcef2751e` (2026-12-01)
- `chihiro/Image.gz` Git blob: `9ecb3a255be123140cddbea13f96b7c9cd9a1fbc`, 16,677,079 bytes
- The update commit message explicitly says the image was built from `MillenniumOSS/android_kernel_common_millennium_android12-5.10`, branch `chihiro-main`, source commit `64f3fa590c50062bfba48099084a218be27ce7db`.
- That exact source commit's Makefile reports Linux `5.10.275`.

This corrects the earlier assumption that the current prebuilt image was built from the older `android_kernel_common_android12-5.10:chihiro-rebase` branch at 5.10.257. The common prebuilt README still names that older source repository/branch, but the newer prebuilt update commit contains explicit, more recent source provenance. The 5.10.257 source branch must not be used as the exact active build target.

### Exact 5.10.275 source checks

At source commit `64f3fa590c50062bfba48099084a218be27ce7db`:
- `gki_defconfig` enables `CONFIG_KPROBES=y`, `CONFIG_MODULES=y`, `CONFIG_MODULE_UNLOAD=y`, `CONFIG_MODVERSIONS=y`, `CONFIG_EXT4_FS=y`, `CONFIG_LTO_CLANG_FULL=y`, and `CONFIG_CFI_CLANG=y`.
- `build.config.gki.aarch64` references `android/abi_gki_aarch64.xml`, includes MediaTek and Transsion KMI symbol lists, and enables strict KMI enforcement / trimming settings.
- The exact 5.10.275 ABI XML contains 7,298 unique exported symbol CRC records and has `module_layout=0x7c24b32d`.
- Repeating the four-module `__versions` comparison against this exact 5.10.275 ABI XML produced the same results: board_temp 21/21 found, mali_kbase_mt6789 341/386 found, fpsgo 9/58 found, cpufreq_sugov_ext 106/107 found; zero CRC mismatches among the 477 imported-symbol entries represented in the ABI XML. All four module_layout CRCs match.
- The exact 5.10.275 `kernel/module.c` also contains `same_magic(..., has_crcs)`; when CRCs are present it skips the first release token before comparing the remaining vermagic string. It then validates `module_layout` and imported symbol CRCs through the normal MODVERSIONS path.

### Exact device-tree wiring

The LH7n `lineage-24.0/BoardConfig.mk` was fetched directly. It sets `LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz`, obtains DTB/DTBO and ramdisk/vendor_dlkm modules from the separate `device/tecno/LH7n-kernel` repository, and targets `mt6789`. This confirms the published community-ROM build wiring, not a stock-HiOS drop-in package.

### Updated interpretation

The correct comparison is now stock V782 5.10.209 against the exact published Chihiro prebuilt sourced from Linux 5.10.275—not 5.10.257. The module-loader source confirms that the first vermagic release token is ignored when CRCs are present, so the sublevel difference is not automatically fatal. The four sampled modules show a strong partial CRC match against the exact 5.10.275 ABI XML.

Still unresolved: the 95 imports in the four samples absent from the GKI ABI XML, the full remaining 173 vendor modules, the exact vendor-module provider CRCs and exact DTB/DTBO/module bundle commit pairing. Therefore the decision remains **NO-GO for installation/flashing** until all required imports and bundle provenance are validated.

References:
- https://github.com/MillenniumOSS/android_device_millennium_common-kernel/commit/992ccd685dcec356a3348e22b679750dcef2751e
- https://github.com/MillenniumOSS/android_kernel_common_millennium_android12-5.10/commit/64f3fa590c50062bfba48099084a218be27ce7db
- https://github.com/MillenniumOSS/android_device_tecno_LH7n/blob/lineage-24.0/BoardConfig.mk

No image was downloaded, patched, built, booted or flashed. No module was loaded and no device partition was changed.


## Critical provenance correction and exact Chihiro prebuilt — 2026-12-18

**Correction:** the previously inspected repository `MillenniumOSS/android_kernel_common_android12-5.10` branch `chihiro-rebase` (Linux 5.10.257) is **not** the source revision named by the published common-kernel prebuilt. Do not use that 5.10.257 branch as the candidate source for the prebuilt described below.

The common prebuilt repository `MillenniumOSS/android_device_millennium_common-kernel`, branch `seventeen`, README identifies `chihiro/Image.gz` as KagamiChihiro and says it is built from `MillenniumOSS/android_kernel_common_millennium_android12-5.10`, branch `chihiro-main`.

Exact public provenance found:
- Prebuilt repository branch head commit: `992ccd685dcec356a3348e22b679750dcef2751e` (2026-12-01).
- Chihiro image path: `chihiro/Image.gz`.
- Image Git blob SHA: `9ecb3a255be123140cddbea13f96b7c9cd9a1fbc`.
- Image size: 16,677,079 bytes.
- Prebuilt commit message explicitly says it was compiled from source commit `64f3fa590c50062bfba48099084a218be27ce7db` in `MillenniumOSS/android_kernel_common_millennium_android12-5.10`.
- The source commit is on `chihiro-main`; its Makefile reports Linux **5.10.275**, not 5.10.257.
- Source commit's `android/abi_gki_aarch64.xml` blob SHA: `0b41652cdef1ae3d70d9414a920f51e021a9f233`, containing 7,298 symbol CRC records.
- Chihiro ABI XML reports `module_layout` CRC `0x7c24b32d`.

The LH7n device tree `BoardConfig.mk` explicitly sets `LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz`, and loads DTB/DTBO and vendor modules from the LH7n kernel-assets repository. Its common prebuilt README lists LH7n among devices intended for Chihiro. This establishes the intended ROM build pairing, not compatibility with stock HiOS as a whole.

### Four vendor-module CRC spot checks against the exact Chihiro ABI XML

The `__versions` entries of four LH7n vendor modules from `android_device_tecno_LH7n-kernel` branch `sixteen-mck` were parsed and compared to the ABI XML from exact source commit `64f3fa...`:

| Module | Imports | Present in Chihiro ABI XML | CRC mismatches |
|---|---:|---:|---:|
| `board_temp.ko` | 21 | 21 | **0** |
| `mali_kbase_mt6789.ko` | 386 | 341 | **0** |
| `fpsgo.ko` | 58 | 9 | **0** |
| `cpufreq_sugov_ext.ko` | 107 | 106 | **0** |

All four also carry `module_layout` CRC `0x7c24b32d`, matching the exact Chihiro ABI XML. All symbol imports present in that GKI ABI XML matched their recorded CRCs in these four modules.

Imports absent from the GKI ABI XML remain unresolved; they may be vendor-private symbols provided by other modules or by the device-specific kernel build. In particular, the four-module spot check does **not** prove the complete 177-module dependency graph or all vendor-to-vendor symbol CRCs.

### Exact source config

The exact `chihiro-main` source commit has `CONFIG_KPROBES=y`, `CONFIG_LTO_CLANG_FULL=y`, `CONFIG_CFI_CLANG=y`, `CONFIG_MODULES=y`, `CONFIG_MODULE_UNLOAD=y`, and `CONFIG_MODVERSIONS=y` in its `gki_defconfig`. The build config enables strict KMI enforcement and trimming of non-listed KMI symbols.

### Revised status

- Exact Chihiro prebuilt and source commit provenance: **FOUND**.
- Candidate source version: **5.10.275** (the earlier 5.10.257 source branch was not the selected prebuilt source).
- Four representative vendor modules vs exact Chihiro GKI ABI CRCs: **PASS for all checked GKI symbols**.
- Vendor-private symbol CRCs and complete module set: **NOT YET VERIFIED**.
- Exact prebuilt binary was identified by Git blob and size; its bytes were not independently downloaded/rebuilt in this pass.
- Static compatibility with the entire V782 stock kernel/module environment: **NOT PROVEN**.
- Installation/flash decision remains **NO-GO** pending full module graph/CRC and artifact pairing checks.


## 2026-12-18 — Four-module CRC audit extended through vendor providers

The earlier 95 imports absent from the GKI ABI XML were investigated against the actual CRC export records (`__crc_<symbol>`) of LH7n provider modules from `android_device_tecno_LH7n-kernel:sixteen-mck` and the ramdisk module set.

This resolved the previously missing imports for all four sampled consumers:

| Consumer | Total imports | Resolved by exact Chihiro GKI ABI | Resolved by LH7n provider modules | Unresolved | CRC mismatches |
|---|---:|---:|---:|---:|---:|
| board_temp.ko | 21 | 21 | 0 | 0 | 0 |
| mali_kbase_mt6789.ko | 386 | 341 | 45 | 0 | 0 |
| fpsgo.ko | 58 | 9 | 49 | 0 | 0 |
| cpufreq_sugov_ext.ko | 107 | 106 | 1 | 0 | 0 |
| **Total** | **572** | **477** | **95** | **0** | **0** |

All 572 imported-symbol records across these four modules were resolved, with exact CRC matches and no mismatches. For the Mali module, the provider exports were found across modules including `ged.ko`, `mtk_gpufreq_wrapper.ko`, `gpueb.ko`, `mtk_fpsgo.ko`, `mtk_gpu_qos.ko`, `sspm_v3.ko`, `mtk_gpu_hal.ko`, `mrdump.ko`, `irq-dbg.ko` and `tinysys-scmi.ko`. The `set_cpu_min_opp` import in `cpufreq_sugov_ext.ko` matches the export in `thermal_interface.ko` at CRC `0x08217b97`.

This materially strengthens the device-specific ABI evidence: the non-GKI symbols were not simply assumed to be missing; their actual vendor/ramdisk providers and CRCs were checked. It remains a four-module spot-check, not a full audit of all 177 vendor_dlkm modules plus all ramdisk modules. Exact asset bundle commit pairing and runtime behavior are still open.

Detailed method and provider evidence: [docs/LH7N_VENDOR_MODULE_CRC_SPOTCHECK.md](docs/LH7N_VENDOR_MODULE_CRC_SPOTCHECK.md).

**Updated status:** four sampled modules have a complete static import-CRC match against the exact Chihiro 5.10.275 ABI and LH7n provider exports. Overall status remains UNKNOWN / NO-GO for installation or flashing until the remaining required module set and exact DTB/DTBO/module bundle provenance are validated.


### Module inventory scope update (2026-12-18)

The LH7n `vendor_dlkm` asset directory contains 201 `.ko` files. Its `modules.load` contains 177 unique entries, all of which have matching module files; 24 additional modules are present but not in the default load list. The four sampled consumers are among the 177 default-load modules.

The four-consumer CRC audit is complete for those consumers, but provider modules' own imports have not all been validated. Matching a consumer's import CRC to a provider export does not certify that provider's own dependency chain. Full default-load dependency-closure validation remains required; the 24 optional modules are a secondary scope.


### Exact-source build-artifact search (2026-12-18)

The exact 5.10.275 source repository's public Actions runs API reports only three runs, all Dependabot dependency-graph updates; there are no kernel build runs in the available Actions history. The exact source commit tree also did not expose a committed `Module.symvers` file. Therefore no matching build-produced `Module.symvers` or downloadable kernel build artifact was found through this repository's public CI history.

This explains why the remaining provider/kernel CRC closure cannot be certified from a ready-made build artifact. The published ABI XML and the device module binaries allow the four-module spot-check above, but a full exact-build `Module.symvers` or equivalent generated export-CRC table is still the preferred evidence for the entire module set.
