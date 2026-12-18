# Chihiro prebuilt source provenance correction

Date: 2026-12-18
Status: source provenance identified; ABI compatibility remains unproven.

## Key correction

The published Chihiro `Image.gz` in `MillenniumOSS/android_device_millennium_common-kernel` branch `sixteen-qpr2` is not documented as being built from `chihiro-rebase`.

The common-kernel branch commit `40186c4f435032c4ec05472b5f2385d5c274fad7` (2026-08-09) explicitly states that Chihiro was compiled from:

- Source repository: `MillenniumOSS/android_kernel_common_android12-5.10`
- Source branch: `chihiro-lnx-stable`
- Source commit: `fc7c7a17a1f0cced21503002d8dda7ce9c0ea2cf`

The Makefile at that exact source commit reports:
- VERSION=5
- PATCHLEVEL=10
- SUBLEVEL=264

Therefore the relevant published Chihiro kernel source baseline is **5.10.264**, not the previously inspected `chihiro-rebase` 5.10.257 branch. The 5.10.257 branch must not be used as the provenance basis for this Image.gz.

## Published prebuilt identity

Common-kernel branch: `sixteen-qpr2`
- Branch tree SHA: `40186c4f435032c4ec05472b5f2385d5c274fad7`
- Image path: `chihiro/Image.gz`
- Git blob SHA: `de4b3e212626f7fb58427ed71f574d67e78775ca`
- Size: 16,686,965 bytes

This identifies the repository object but does not independently prove that this Image.gz is paired with the LH7n `sixteen-mck` vendor_dlkm module binaries. That pairing still needs explicit provenance.

## KMI list scope

The exact `build.config.gki.aarch64` on the previously inspected `chihiro-rebase` branch lists the base AArch64 KMI list plus many additional lists, including:
- `android/abi_gki_aarch64_mtk`
- `android/abi_gki_aarch64_transsion`
- generic, core, type-visibility, argument, and other platform lists.

It also sets `TRIM_NONLISTED_KMI=1`, `KMI_SYMBOL_LIST_STRICT_MODE=1`, and `KMI_ENFORCED=1`.

The three-list symbol-name counts previously calculated for the four sample LH7n modules are therefore only a preliminary subset check, not a complete KMI/export/CRC result. The exact build configuration and lists at source commit `fc7c7a17...` must be re-read before any definitive comparison.

## Relationship to the phone's stock kernel

Phone V782 kernel:
`5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`

Published Chihiro source:
`5.10.264`

This is a 55-patchlevel difference. The release string difference is not by itself a complete module ABI verdict, because versioned module loading can compare CRCs and the non-release vermagic flags separately. But it is also not a reason to assume compatibility.

The LH7n `sixteen-mck` vendor_dlkm branch has an exact 177/177 module-name/order match against the user's stock report. Four sampled modules match the stock-reported sizes and show:
- vermagic suffix `SMP preempt mod_unload modversions aarch64`
- a `__versions` section
- `module_layout` CRC `0x7c24b32d`

Those checks are encouraging, but do not prove all imported symbol CRCs match the exact 5.10.264 Image.gz.

## Mandatory remaining gates

1. Inspect `build.config.gki.aarch64`, KMI lists, config and source metadata at exact commit `fc7c7a17...`, not only at `chihiro-rebase`.
2. Establish that the `sixteen-mck` LH7n vendor_dlkm modules were built for the exact published Chihiro Image.gz or prove their full CRC compatibility with it.
3. Obtain the exact candidate build's generated export/CRC data (`Module.symvers`, `vmlinux`/ABI dump or equivalent).
4. Compare every imported symbol CRC for every required vendor module; account for inter-module providers.
5. Verify the KSUN integration and build against this exact 5.10.264 source commit before making any install recommendation.

## Decision

**NO-GO for installation or flashing.** We have corrected the source provenance, but have not completed the exact Image.gz-to-vendor-modules pairing or full symbol CRC checks. Keep the known-good stock boot path intact.

No kernel was built, loaded, installed, or flashed during this research.


## Follow-up: exact source-commit KMI/config inspection (2026-12-18)

The exact source commit `fc7c7a17...` was inspected directly. Its `build.config.gki.aarch64` has the same KMI-list layout previously observed on `chihiro-rebase`:
- Base list: `android/abi_gki_aarch64`
- Additional lists include `android/abi_gki_aarch64_mtk` and `android/abi_gki_aarch64_transsion`, plus core, generic, type-visibility, argument and other platform lists.
- `TRIM_NONLISTED_KMI=1`, `KMI_SYMBOL_LIST_STRICT_MODE=1`, `KMI_ENFORCED=1`.

Exact list blob identities at `fc7c7a17...`:
- base AArch64: `57914f291962e4b51885ee2cf3f3e449764a034f`
- MTK: `4accdf1c433f5d870311d3b8ebdd99a853d0e5d8`
- Transsion: `d8f080416a6365fd44f70db165232bc1bd8339c4`

The exact commit's `gki_defconfig` blob is `f631f6fd9f088795479a83ed35eccf9095eb061e`. Its `drivers/Makefile` and `drivers/Kconfig` still have no KSUN integration entry. The previously calculated sample-module symbol-name counts using only base/MTK/Transsion remain a subset check: the build config lists many additional KMI lists, and symbol availability/CRC still needs validation against the exact built kernel export data.

This confirms the list configuration but does not supply the generated `Module.symvers`/ABI CRC artifact. No compatibility pass is granted.
