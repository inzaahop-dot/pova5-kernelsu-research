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
