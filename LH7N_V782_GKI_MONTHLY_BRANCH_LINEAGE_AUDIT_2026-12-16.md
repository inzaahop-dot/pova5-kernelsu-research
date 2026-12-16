# LH7n V782 GKI monthly-branch lineage audit — 2026-12-16

## Target identity

- Device: TECNO POVA 5 / LH7n / MT6789
- Firmware: LH7n-H894LM-U-RU-250416V782
- Stock kernel release: 5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497
- Stock kernel build banner: #1 SMP PREEMPT Fri Jun 28 13:58:53 UTC 2024

## 1. New exact build-config clue from the user's own V782 file

Re-fetched /lh7n/stock_kernel_config.txt from the user's Dropbox and confirmed these exact entries:

- CONFIG_CC_VERSION_TEXT = Android clang 12.0.5, based on r416183b
- CONFIG_KPROBES=y
- CONFIG_LTO_CLANG_FULL=y
- CONFIG_CFI_CLANG=y
- CONFIG_MODULES=y
- CONFIG_MODVERSIONS=y
- CONFIG_TRIM_UNUSED_KSYMS=y
- CONFIG_UNUSED_KSYMS_WHITELIST points to:
  /mnt/disks/build-disk/src/android/common-android12-5.10-2024-05/out/android12-5.10/common/abi_symbollist.raw

This is stronger provenance evidence than the kernel release string alone: the installed V782 kernel config preserves the build output path of a Google Android common 5.10 monthly branch snapshot, specifically the May 2024 branch naming.

Important limitation: a build path is provenance metadata, not a cryptographic source identity. It does not reveal the exact source commit, local patch series, final allowlist contents, Module.symvers, or vmlinux.

## 2. Independent cross-device corroboration

The same compiler identity and same CONFIG_UNUSED_KSYMS_WHITELIST path were found in public stock kernel configs for:
- TECNO LI9 (public boot config dump)
- Infinix NOTE 30 (public proc/.config dump)
- DuoQin Qin F25 (public stock-device.config)

These are other devices/builds. They corroborate a shared build environment and monthly source branch, but do not establish that their final exported symbol sets or CRCs match the LH7n V782 RU kernel.

The DuoQin Qin F25 project reports the same full stock release string and documents a clean AOSP android12-5.10.209_r00 rebuild. Its README says it compared 11,860 common exported-symbol CRCs against its own stock vmlinux with zero mismatches, and found the stock config's source path pointed to common-android12-5.10-2024-05 rather than the public android12-5.10.209_r00 tag. This is a useful independent investigation, but its hardware is MT8786 and its measured CRC result is for that device only. It is not a measurement of TECNO LH7n V782.

## 3. What the May 2024 path means for this audit

The config path explicitly points to the generated raw ABI symbol allowlist:
- TRIM_UNUSED_KSYMS is enabled.
- The kernel build used a generated abi_symbollist.raw file as the whitelist input.
- The exact contents of that V782 build-time file are not embedded in the path and have not yet been recovered.

This matters because the KSUN LKM imports must be compared against the actual exported/allowed symbol set and CRCs. A generic AOSP MTK KMI list or another OEM's config is only a reference.

## 4. Search for the actual whitelist and source snapshot

A GitHub code search for abi_symbollist.raw and the May 2024 branch path returned multiple stock config dumps but did not expose the generated raw whitelist itself.

The monthly branch name is referenced by public build workflows and kernel documentation. A related AOSP tag android12-5.10-2024-05_r1 appears in a public kernel repository, but that is not proof it is byte-identical to the exact monthly branch snapshot used to build this V782 image.

Still missing:
- exact source commit used by TECNO for V782
- any TECNO-local patch series on top of the common monthly branch
- the V782 generated abi_symbollist.raw
- V782 Module.symvers / vmlinux / System.map
- a complete provider/export and CRC map for the exact stock kernel

## 5. Compatibility conclusion

This is a meaningful advance in identifying the stock build lineage: the user's V782 config directly names Google's common-android12-5.10-2024-05 output tree and the expected May 2024 ABI allowlist generation.

It does not prove that the kernel is an unmodified AOSP tag build, nor does it provide the actual exported symbols or CRCs. The other-device CRC comparison cannot be transferred to LH7n.

**Decision:** KSUN LKM compatibility with stock HiOS V782 RU remains unverified. Do not treat the shared branch path, compiler, kernel release string, or another OEM's zero-CRC-difference report as a compatibility certificate. Research only; no modules loaded, no security settings changed, and no boot image or partition modified.
