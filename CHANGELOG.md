

## 2026-12-16 — CiRCLING LH7n kernel-lineage audit

- Inspected CiRCLING's LH7n device tree and kernel-assets repository (16.2), plus the Millennium common-kernel README and Chihiro source branch.
- Confirmed CiRCLING uses a shared prebuilt chihiro/Image.gz; its device-specific repo supplies LH7n DTB/DTBO and vendor modules rather than a stock LH7n kernel source tree.
- The documented Chihiro source branch is Linux 5.10.257 with KagamiChihiro-MillenniumTeam localversion, not the stock V782 kernel 5.10.209.
- Confirmed the CiRCLING proprietary-files list identifies source blobs as LH7n-H894JKLM-U-GL-250416V781, not the user's LH7n-H894LM-U-RU-250416V782.
- The current kernel-assets tree has DTB/DTBO, ramdisk and vendor_dlkm modules, but no device-specific Image.gz, vmlinux, System.map or Module.symvers.
- Added LH7N_CIRCLING_KERNEL_LINEAGE_AUDIT_2026-12-16.md.
- KSUN LKM compatibility with stock V782 RU remains unverified; no module loaded and no device settings or partitions changed.


## 2026-12-16 — V782 May 2024 GKI build-lineage clue

- Re-fetched the user's exact stock_kernel_config.txt from Dropbox and confirmed CONFIG_UNUSED_KSYMS_WHITELIST points to the Google common-android12-5.10-2024-05 output tree's abi_symbollist.raw.
- Confirmed the same compiler identity (Android Clang 12.0.5 based on r416183b), KPROBES, LTO, CFI, MODULES, MODVERSIONS and TRIM_UNUSED_KSYMS settings in the user's V782 config.
- Cross-checked public stock configs from TECNO LI9, Infinix NOTE 30 and DuoQin Qin F25; they contain the same May 2024 build-path pattern. Treated this as shared build-lineage corroboration, not proof of identical device ABI.
- Reviewed the DuoQin F25 project's report of 11,860 matching exported-symbol CRCs against its own stock vmlinux; explicitly excluded that MT8786 result from any LH7n V782 compatibility claim.
- GitHub search found stock config dumps and references to the May 2024 branch, but not the generated V782 abi_symbollist.raw or exact TECNO source commit.
- Added LH7N_V782_GKI_MONTHLY_BRANCH_LINEAGE_AUDIT_2026-12-16.md.
- KSUN LKM compatibility with V782 RU remains unverified; no modules loaded and no device settings or partitions changed.
