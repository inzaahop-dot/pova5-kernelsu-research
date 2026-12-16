# KernelSU Next v3.4.2 Android 12 / 5.10 LKM artifact audit

Audit date: 2026-12-16  
Target: TECNO POVA 5 / LH7n / stock V782 / Linux 5.10.209

## 1. Exact identity of the user's previously reported .ko

The official KernelSU-Next v3.4.2 GitHub release publishes:

- Asset: `aarch64_android12-5.10_kernelsu.ko`
- Size: 481,672 bytes
- SHA-256: `9978f9f6b791d9cae8ccab204b4084bb5f5cda5e7641c01809429a93f046a970`
- Release: https://github.com/KernelSU-Next/KernelSU-Next/releases/tag/v3.4.2

This SHA-256 is an exact match for the checksum previously supplied for the user's `aarch64_android12-5.10_kernelsu.ko`. Therefore that file is the official v3.4.2 generic Android12/5.10 release asset, not a module individually compiled for the TECNO LH7n.

The same release also publishes `android12-5.10_susfs_guard_lkm.ko` (579,072 bytes; SHA-256 `e1d88a2e295409a60cdb31c09e0b2993065b89c8fb9030526aa147663c0d4f0b`). Its existence does not establish LH7n compatibility either.

## 2. What the upstream build actually targets

The v3.4.2 upstream workflow `.github/workflows/ddk-lkm-ksu.yml` builds the ARM64 module in a DDK container selected by the KMI string. The build command is:

```sh
CONFIG_KSU=m CC=clang make
```

The workflow names the artifact by KMI and uploads it as an Android KMI-wide module. It does not build against the LH7n's exact stock kernel tree, resolved config, stock `Module.symvers`, or stock `vmlinux`.

The official workflow's DDK KMI target is therefore evidence of generic Android12/5.10 KMI support, not proof of compatibility with this device's V782 vendor kernel.

## 3. KSU prerequisites confirmed in upstream Kconfig

The current KernelSU-Next `kernel/Kconfig` defines `KSU` as tristate and requires:

- `CONFIG_KPROBES`
- `CONFIG_EXT4_FS`

It documents selecting M to produce `kernelsu.ko`.

The user's stock config evidence previously supplied in this project includes `CONFIG_KPROBES=y`, `CONFIG_EXT4_FS=y`, and `CONFIG_MODULES=y`. These are encouraging prerequisites, but they do not prove that the released LKM's complete imported-symbol set is exported by the stock kernel.

## 4. Important limitation of upstream check_symbol.c

The upstream `kernel/tools/check_symbol.c` does the following:

1. Requires an ELF64 module and symbol tables.
2. Requires the module's `__versions` section to exist and have size zero.
3. Checks that each undefined module symbol is present and defined in the supplied `vmlinux` symbol table.
4. Warns if a symbol is not globally or weakly bound.

It does **not** compare imported-symbol CRCs with the stock LH7n CRC table. It also does not prove that each symbol is exported with the required GPL/export namespace or is otherwise available to the running module loader.

Consequently, a successful run of this checker against a generic GKI `vmlinux` would not certify compatibility with stock V782.

## 5. What the LH7n vendor-module CRC observations do and do not establish

The repository contains a reconstructed partial table from the `__versions` sections of public MillenniumOSS LH7n `vendor_dlkm` modules:

- 198 modules with the reported stock-like `5.10.209-android12-9-03722-g174995868616-dirty` vermagic;
- 12,140 observed version records;
- 2,734 unique symbol/CRC pairs.

These are imported-symbol observations from vendor modules. They are not the original stock `Module.symvers`, do not identify the provider/export status of every symbol, and are not a complete list of all kernel exports. They can be used as a partial consistency reference only.

The MillenniumOSS payloads are community-ROM assets. Although their module vermagic matches the reported stock kernel release line, their provenance is not sufficient to claim they are byte-for-byte the user's V782 vendor_dlkm set.

## 6. Current compatibility verdict

| Check | Result |
|---|---|
| Official KSUN v3.4.2 Android12/5.10 LKM exists | Confirmed |
| User's reported SHA matches that official release asset | Confirmed |
| Stock config has KSU's basic KPROBES and EXT4 prerequisites | Reported by user; consistent with upstream Kconfig |
| LKM compiled specifically against LH7n V782 | Not confirmed |
| All LKM imports verified against stock V782 exports | Not confirmed |
| LKM CRCs verified against stock V782 | Not confirmed |
| Runtime load tested on LH7n | Not performed |

**Conclusion:** the previously supplied `aarch64_android12-5.10_kernelsu.ko` is authentic official KernelSU-Next v3.4.2 Android12/5.10 generic LKM. It is a relevant candidate for static ABI analysis, but must not be described as a ready or verified module for stock TECNO POVA 5 V782. The partial vendor CRC dataset narrows the investigation but cannot alone validate it.

No module was installed or loaded, and no boot image or kernel partition was modified.

## Sources

- Official release and asset metadata: https://github.com/KernelSU-Next/KernelSU-Next/releases/tag/v3.4.2
- Official LKM DDK workflow: https://github.com/KernelSU-Next/KernelSU-Next/blob/v3.4.2/.github/workflows/ddk-lkm-ksu.yml
- KernelSU-Next Kconfig: https://github.com/KernelSU-Next/KernelSU-Next/blob/dev/kernel/Kconfig
- KernelSU-Next symbol checker: https://github.com/KernelSU-Next/KernelSU-Next/blob/dev/kernel/tools/check_symbol.c
- Existing LH7n vendor CRC observations: https://github.com/inzaahop-dot/pova5-kernelsu-research/blob/main/research-artifacts/LH7N_V782_VENDOR_MODULE_CRC_OBSERVATIONS.tsv
