# LH7n V782 — consolidated symbol/CRC and kheaders audit (2026-12-16)

Status: static review only. No kernel module was loaded and no boot/vendor_boot/vbmeta partition was changed.

## New Dropbox review

Reviewed the current `/lh7n` listing and readable reports:
- `v782report.txt`
- `stock_kernel_config.txt`
- `rama982_deep_report.txt`
- `mahiru_symbols.txt`
- `mahiru_crc_report.txt`
- `mahiru_elf_report.txt`

The binary archives `kheaders-5.10.209.tar.xz` and `rama982-gki-kernel-v1.11-5.10.209.zip` were not unpacked in this pass. Do not infer their internal file lists from their names or sizes.

## Stock V782 configuration facts

The stock config confirms:
- `CONFIG_IKHEADERS=y`
- `CONFIG_KPROBES=y`
- `CONFIG_MODULES=y`
- `CONFIG_MODVERSIONS=y`
- `CONFIG_MODULES_USE_ELF_RELA=y`
- `CONFIG_KALLSYMS=y`, `CONFIG_KALLSYMS_ALL=y`
- `CONFIG_LTO_CLANG_FULL=y`
- `CONFIG_CFI_CLANG=y`, `CONFIG_CFI_CLANG_SHADOW=y`
- `CONFIG_DEBUG_INFO=y`, `CONFIG_DEBUG_INFO_DWARF4=y`
- `# CONFIG_DEBUG_INFO_BTF is not set`
- `# CONFIG_MODULE_SIG is not set`

Implications:
1. IKHEADERS is enabled, so the running kernel can expose a compressed header archive via the kernel's IKHEADERS mechanism. This does not imply that `Module.symvers`, `vmlinux`, or `System.map` are embedded in that archive.
2. BTF is disabled in this stock config, so `/sys/kernel/btf/vmlinux` is not a realistic source of the missing stock export table.
3. KPROBES and MODULES being enabled satisfy only basic configuration prerequisites; they do not prove that a particular third-party LKM can resolve its imports or match the stock ABI.

## Symbol/CRC evidence quality

- The Mahiru symbol report identifies a different kernel line: `5.10.245-Mahiru-v5.1-Rose-MillenniumTeam+`. Its listed symbols are only a few marker names, not a complete export list for LH7n V782.
- The Mahiru CRC report says `vmlinux: data` and reports zero CRC symbols. It is not a usable CRC source.
- The Mahiru ELF report records ELF and symbol-section markers in an image, but it does not provide a decoded stock V782 export table or per-symbol CRCs.
- V782 report contains vendor module inventory and metadata. Vendor module imports/CRCs are not equivalent to the kernel's exported symbol table: they show dependencies of those modules, not every symbol the kernel exports.
- No readable `Module.symvers`, `System.map`, or decoded stock `vmlinux` was found in the current folder listing.

## Rama982 archive finding

The deep report's extracted strings describe a custom image:
`5.10.209-rama982-gki-v1.11-ksu-gef65a86e71bd`
with an AnyKernel script targeting `block=boot`, `do.modules=0`, `do.systemless=1`, and `flash_boot`.

The image contains classic KernelSU-style strings and kprobe hooks. This does not establish that it is KernelSU Next, and it is a custom boot-kernel package rather than a standalone LKM for stock V782. Its base kernel version matching 5.10.209 does not establish matching build ID, config, exports, CRCs, CFI/LTO details, or vendor ABI.

## Current decision

| Check | Result |
|---|---|
| Stock KPROBES and MODULES | Confirmed enabled |
| Stock MODVERSIONS | Confirmed enabled |
| Stock IKHEADERS | Confirmed enabled |
| Stock BTF | Confirmed disabled |
| Exact stock V782 export list | Not obtained |
| Exact stock V782 CRC set / Module.symvers | Not obtained |
| Official KSUN 3.4.2 imports fully resolved against stock V782 | Not proven |
| Safe to load official KSUN LKM on stock V782 | No evidence to approve |

## Next technically useful evidence

The most useful remaining read-only device checks are:
- confirm whether `/sys/kernel/kheaders.tar.xz` exists and can be copied/read;
- inspect the archive's file list for generated headers/config (not assume it contains Module.symvers);
- inspect `/proc/kallsyms` and `/proc/kallsyms` access state (addresses may be zeroed);
- inspect `/sys/module/*/sections` and `/proc/modules` only as supplementary runtime metadata.

These checks cannot manufacture missing export CRCs. The decisive route remains obtaining the exact stock V782 build outputs (especially `Module.symvers` or `vmlinux` with usable export metadata), or an authoritative vendor source/build tree.

**Safety boundary:** do not load the generic KSUN LKM or flash the Rama982 custom image as a substitute for proof.