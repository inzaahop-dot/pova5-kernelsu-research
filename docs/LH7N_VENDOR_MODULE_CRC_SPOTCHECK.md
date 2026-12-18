# LH7n vendor-module CRC spot-check — exact Chihiro 5.10.275 source

Audit date: 2026-12-18  
Status: **four-module spot-check complete; full vendor set still pending**

## Exact target source

The current published common Chihiro prebuilt was traced to source commit:

- Repository: `MillenniumOSS/android_kernel_common_millennium_android12-5.10`
- Commit: `64f3fa590c50062bfba48099084a218be27ce7db`
- Kernel Makefile version: Linux 5.10.275
- ABI file: `android/abi_gki_aarch64.xml`
- ABI XML records: 7,298
- `module_layout` CRC: `0x7c24b32d`

The exact prebuilt update commit is `992ccd685dcec356a3348e22b679750dcef2751e`; its `chihiro/Image.gz` blob is `9ecb3a255be123140cddbea13f96b7c9cd9a1fbc`.

## Method

For each sampled LH7n module, parse the actual ELF64 `__versions` section. Each 64-bit `struct modversion_info` record contains an unsigned-long CRC followed by the imported symbol name.

Resolve each import against:
1. the exact Chihiro 5.10.275 GKI ABI XML CRC map; or
2. the `__crc_<symbol>` export records of the matching LH7n vendor modules from the device-assets repository.

Compare the consumer's imported CRC to the provider's exported CRC. A symbol is counted as resolved only when the CRC matches.

## Results

| Consumer module | Imported entries | Resolved from Chihiro GKI ABI | Resolved from LH7n provider modules | Unresolved | CRC mismatches |
|---|---:|---:|---:|---:|---:|
| `board_temp.ko` | 21 | 21 | 0 | 0 | 0 |
| `mali_kbase_mt6789.ko` | 386 | 341 | 45 | 0 | 0 |
| `fpsgo.ko` | 58 | 9 | 49 | 0 | 0 |
| `cpufreq_sugov_ext.ko` | 107 | 106 | 1 | 0 | 0 |
| **Total** | **572** | **477** | **95** | **0** | **0** |

All 572 imported-symbol records in these four modules were resolved and their CRCs matched exactly. The four modules also share `module_layout=0x7c24b32d`, matching the exact Chihiro 5.10.275 ABI XML.

## Vendor providers observed

The 45 non-GKI imports from `mali_kbase_mt6789.ko` were resolved from matching provider modules, including:
- `ged.ko`
- `mtk_gpufreq_wrapper.ko`
- `gpueb.ko`
- `mtk_fpsgo.ko`
- `mtk_gpu_qos.ko`
- `sspm_v3.ko`
- `mtk_gpu_hal.ko`
- `mrdump.ko`
- `irq-dbg.ko`
- `tinysys-scmi.ko`

The `set_cpu_min_opp` import in `cpufreq_sugov_ext.ko` was resolved from `thermal_interface.ko`; both sides carry CRC `0x08217b97`.

The `fpsgo.ko` non-GKI imports were also found among the selected vendor-provider export tables with matching CRCs.

## Scope and limits

This is a full import-CRC match for these four sampled modules only. It is not a full validation of all 177 vendor_dlkm modules plus the ramdisk modules. The exact candidate Image.gz is source-pinned, but the precise commit pairing of the DTB/DTBO and all module assets still needs to be established.

A successful static CRC match does not prove runtime stability, CFI safety, correct boot integration, or compatibility with stock HiOS. No modules were loaded, no kernel was built, and no partition was modified.

## Current decision

**Promising partial compatibility evidence; overall status remains UNKNOWN / NO-GO for installation or flashing.** The next step is to extend the same CRC audit to the remaining required module set and pin the exact device asset bundle revision.


## Module inventory and dependency-closure caveat

The `vendor_dlkm` directory in the same `sixteen-mck` branch contains 201 `.ko` files. Its `modules.load` file lists 177 unique modules; 24 additional `.ko` files are present but not listed for the default load sequence. The four audited consumers are in the 177-entry load list.

The CRC comparison above validates each sampled consumer's imports against GKI ABI records or provider-module export CRCs. It does **not** yet validate every provider module's own imports or every module in the 177-entry default load list. A provider can export the correct CRC for a consumer while still having an unresolved dependency of its own. Full dependency-closure validation is still required.
