# MT6789 / Android 14 / Linux 5.10.209 — KernelSU Next reference

**Status: research reference only. Not a TECNO LH7n kernel image and not a flash recommendation.**

## Why this lead matters

The OnePlus Pad Go (OPD2304/OPD2305) is listed in the Droidspaces community-supported devices table with:
- SoC: MediaTek MT6789
- Android 14 / OxygenOS 14
- Kernel: android12-5.10.209
- Root: KernelSU Next + SUSFS
- Source: https://github.com/OnePlusOSS/android_kernel_oneplus_mt6789/tree/oneplus/mt6789_u_14.0.0_onepluspad_go

The exact OnePlus source branch Makefile reports:
```
VERSION = 5
PATCHLEVEL = 10
SUBLEVEL = 209
```

This is the closest public source reference found so far for the same SoC and Linux patchlevel as TECNO LH7n V782.

## Important differences / limitations

- OnePlus Pad Go is a different product with different device tree, vendor modules, boot image layout, and proprietary drivers.
- Matching MT6789 + 5.10.209 does not establish matching KMI, symbol CRCs, config, DTB/DTBO, or vendor ABI.
- The OnePlus source branch itself does not expose a KernelSU/KSU integration in the obvious code search. The community device table reports KSUN support, but this may be provided through a separate build/release process or LKM; this has not been proven from the source branch alone.
- WildKernels compatibility notes say its OnePlus kernels are intended for OnePlus stock ROMs; their cross-brand compatibility rules are strict. Do not use a OnePlus ZIP on TECNO.
- No OnePlus Pad Go prebuilt KSUN ZIP has been verified as suitable for TECNO LH7n.

## Relevant public references

1. OnePlus kernel source:
   https://github.com/OnePlusOSS/android_kernel_oneplus_mt6789/tree/oneplus/mt6789_u_14.0.0_onepluspad_go
2. Droidspaces community-supported devices:
   https://github.com/ravindu644/Droidspaces-OSS/blob/main/Documentation/community-supported-devices.md
3. WildKernels OnePlus kernel project:
   https://github.com/WildKernels/OnePlus_KernelSU_SUSFS
4. WildKernels compatibility notes:
   https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/blob/main/compatibility.md

## Relevance to TECNO LH7n

TECNO stock target:
- Device: TECNO LH7n
- SoC: MT6789
- Android: 14 / HiOS 14 V782
- Running kernel: 5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497

This reference is useful for comparing:
- Android 12 GKI 5.10.209 build lineage;
- kernel config and GKI/KMI choices;
- the method used to provide KernelSU Next on a 5.10.209 MT6789 device.

It is not a substitute for the TECNO stock kernel source, exact vendor module ABI, or a verified LH7n boot image.

## Next static checks

1. Compare the OnePlus Pad Go branch's config with the saved LH7n config.
2. Check whether its GKI/KMI symbol list and Module.symvers approach align with the LH7n stock kernel.
3. Identify the exact KSUN delivery mechanism in the WildKernels build pipeline (kernel built-in vs LKM).
4. Continue searching for a source tree matching LH7n's exact release suffix and Transsion vendor modules.

**Safety rule:** no flashing, boot replacement, vbmeta changes, or vendor_dlkm replacement as part of this research. Keep the known-good stock boot backups intact.
