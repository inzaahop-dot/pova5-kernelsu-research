

## 2026-12-16 — CiRCLING LH7n kernel-lineage audit

- Inspected CiRCLING's LH7n device tree and kernel-assets repository (16.2), plus the Millennium common-kernel README and Chihiro source branch.
- Confirmed CiRCLING uses a shared prebuilt chihiro/Image.gz; its device-specific repo supplies LH7n DTB/DTBO and vendor modules rather than a stock LH7n kernel source tree.
- The documented Chihiro source branch is Linux 5.10.257 with KagamiChihiro-MillenniumTeam localversion, not the stock V782 kernel 5.10.209.
- Confirmed the CiRCLING proprietary-files list identifies source blobs as LH7n-H894JKLM-U-GL-250416V781, not the user's LH7n-H894LM-U-RU-250416V782.
- The current kernel-assets tree has DTB/DTBO, ramdisk and vendor_dlkm modules, but no device-specific Image.gz, vmlinux, System.map or Module.symvers.
- Added LH7N_CIRCLING_KERNEL_LINEAGE_AUDIT_2026-12-16.md.
- KSUN LKM compatibility with stock V782 RU remains unverified; no module loaded and no device settings or partitions changed.
