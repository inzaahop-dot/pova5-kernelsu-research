# Linux 5.10 module-loader and Module.symvers correction

Audit date: 2026-12-16  
Target: TECNO POVA 5 / LH7n / stock V782

This note corrects an earlier build-workflow assumption and records the relevant Linux 5.10 loader behavior.

## 1. `modules_prepare` does not generate `Module.symvers`

The Linux 5.10 Kbuild documentation explicitly says that `make modules_prepare` prepares a source tree for external-module compilation but **does not build Module.symvers**, even with `CONFIG_MODVERSIONS=y`. A full kernel build is required to generate the symbol-version file.

Source: https://github.com/torvalds/linux/blob/v5.10/Documentation/kbuild/modules.rst

Therefore the earlier proposed workflow that treated `modules_prepare` as a way to create a matching CRC database was incorrect. It prepares headers/generated configuration, but it does not reconstruct the stock V782 exported-symbol CRC table.

## 2. Linux 5.10 vermagic behavior when a module has an empty __versions section

The Linux 5.10 `kernel/module.c` implementation uses `same_magic(amagic, bmagic, has_crcs)`. If the module has a `__versions` section, it skips the first whitespace-delimited field (the kernel release string) and compares the remaining vermagic flags. The module loader determines `has_crcs` from the presence of the section, not whether the section contains entries.

The same source's `check_version()` iterates the section entries. If the section exists but contains no entry for a symbol, it emits a one-time warning and permits the symbol version check to continue. Thus an empty `__versions` section can avoid both exact release-string comparison and per-symbol CRC matching, while still requiring the rest of vermagic flags to match and still requiring symbol resolution/export eligibility.

Source: https://github.com/torvalds/linux/blob/v5.10/kernel/module.c

This explains why the official KernelSU-Next DDK workflow's checker insists that `__versions` has size zero: it is producing a generic KMI-oriented LKM rather than one compiled with the target device's full stock CRC set.

## 3. What this means for the user's official v3.4.2 module

The user's SHA-256 exactly matches the official release asset `aarch64_android12-5.10_kernelsu.ko`. Upstream's `check_symbol.c` requires an empty `__versions` section and checks unresolved symbol names against a supplied `vmlinux` symbol table.

This design may permit the generic module to pass the kernel-release part of vermagic checking on a 5.10.209 kernel, even though its build container is for generic Android12/5.10. It does **not** make the module device-specific and does not guarantee that all its undefined symbols are exported/resolvable by the stock LH7n kernel.

The partial 2,734-symbol vendor CRC observation set is not the key missing input for this generic empty-versions module: the more immediate missing check is a complete stock V782 export/symbol table and confirmation that every imported KSUN symbol is actually exported and resolvable. A matching `Module.symvers` would be needed to produce a CRC-versioned module, but the upstream generic DDK artifact deliberately has no per-symbol CRC entries.

## 4. Corrected status

- Generic official Android12/5.10 KSUN LKM: confirmed.
- Release asset SHA matches the user's earlier checksum: confirmed.
- Generic empty-`__versions` design: confirmed in upstream checker and Linux 5.10 loader source.
- Ability to ignore the kernel release portion of vermagic when that section exists: confirmed in Linux 5.10 source.
- Exact stock LH7n symbol export/resolution compatibility: still unverified.
- CRC-validated device-specific LKM: not produced.
- Runtime loading on LH7n: not performed.

No module was installed or loaded, and no boot image or kernel partition was modified.
