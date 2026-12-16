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

