# LH7n device and compatibility gate

Status: **design/specification; not yet validated on-device**  
Target: TECNO POVA 5 (LH7n), MT6789, arm64, Android 14 / API 34, V782 stock kernel family.

## Why the 5.10.209 vs 5.10.257 difference matters

The phone's recorded V782 kernel is `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`. The selected Chihiro source branch reports Linux `5.10.257`. These are not interchangeable kernel builds.

A different release prefix is not, by itself, a complete ABI verdict when versioned modules are involved. The decisive checks include:
- exact kernel image/source provenance and build configuration;
- module vermagic flags and `CONFIG_MODVERSIONS` state;
- `module_layout` CRC and **every imported symbol CRC** for every required vendor module;
- CFI/LTO compatibility and the exact vendor DTB/DTBO + module bundle pairing;
- successful reproducible build and static artifact inspection.

The current evidence (177/177 module names in the same order, plus four sampled modules with matching size and `module_layout` CRC) is encouraging but does not satisfy the full symbol-CRC gate.

## Required preflight stages

1. **Device identity (read-only):** verify product/device codename, model family, SoC platform, ABI and Android API. Any unexpected value stops the process.
2. **Running kernel identity:** record the complete `uname -r` string. The known stock V782 family is 5.10.209; Chihiro source is 5.10.257. A mismatch is never silently accepted.
3. **Artifact provenance:** pin the exact Chihiro source commit and prove which exact kernel image, DTB/DTBO and vendor_dlkm modules were produced together.
4. **ABI gate:** compare the complete module import CRC set against the exact candidate kernel's exported symbol CRCs. Missing CRC data means **UNKNOWN / STOP**, not pass.
5. **Configuration gate:** compare required config values, including MODULES, MODVERSIONS, KPROBES, EXT4, CFI and LTO, against the actual candidate build.
6. **KSUN integration gate:** verify the pinned KSUN-Next source integration against a clean Chihiro worktree, then build and inspect artifacts. Source edits alone are not a successful build.
7. **Final decision:** only an all-green, evidence-backed report can mark a candidate statically compatible. Runtime boot/install remains a separate risk and is not authorized by this checker.

## Read-only device script

`scripts/device-compat-check.sh` checks device identity and recognized kernel-release families. It does not write files, change settings, load modules, patch images, or touch partitions.

Important: a PASS from this script means **device preflight passed only**. It does not mean KSUN or any kernel/module package is approved.

## Current decision

**NO-GO for installing or flashing a Chihiro/KSUN package at this stage.** Exact Chihiro image provenance and complete per-symbol CRC validation remain unresolved. Keep the known-good stock boot path intact.


## Latest static ABI evidence (2026-12-18)

Chihiro `chihiro-rebase` contains `android/abi_gki_aarch64.xml` with 7,298 exported symbol CRC records. Its `module_layout` CRC is `0x7c24b32d`, matching four sampled LH7n vendor modules.

A direct `__versions` comparison against the Chihiro ABI XML found:

| LH7n module | Imported symbols | Present in ABI XML | CRC mismatches |
|---|---:|---:|---:|
| board_temp.ko | 21 | 21 | 0 |
| mali_kbase_mt6789.ko | 386 | 341 | 0 |
| fpsgo.ko | 58 | 9 | 0 |
| cpufreq_sugov_ext.ko | 107 | 106 | 0 |

All 477 imported-symbol entries with a matching ABI XML record have identical CRCs. The other 95 entries are not represented in this GKI ABI XML and remain unresolved; they may be provided by device/vendor modules. This is not a full module-set ABI pass.

The Chihiro build config also declares strict KMI enforcement and includes MediaTek and Transsion KMI symbol lists. Exact candidate-kernel `Module.symvers` or equivalent provider CRC evidence is still required to close the missing vendor-symbol checks.

**Current gate:** partial ABI match confirmed for four sampled modules; complete compatibility remains UNKNOWN / NO-GO. Do not install or flash.
