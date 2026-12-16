# LH7n V782 — runtime module inventory and debug-data check (2026-12-16)

This supplement records additional findings from the complete readable `v782report.txt` and the stock config in Dropbox. Static inspection only; no module was loaded and no partition was modified.

## Runtime inventory from v782report.txt

The report contains a large `/proc/modules`-style loaded-module inventory, including MediaTek/Transsion drivers such as `mali_kbase_mt6789`, `mtk_gpufreq_mt6789`, `mtk_fpsgo`, `scheduler`, `mediatek_drm`, camera, audio, modem, storage and connectivity modules.

Crucially, the recorded module addresses are all rendered as `0x0000000000000000`. This is consistent with address restriction/zeroing and means the report cannot be used to recover live module section addresses or a usable symbol map.

The inventory is still useful for confirming that the stock V782 image uses a broad set of vendor modules and that the running kernel has successfully loaded them. It is not a substitute for the kernel export table.

## Debug metadata

The stock config confirms:
- `CONFIG_IKHEADERS=y`
- `CONFIG_DEBUG_INFO=y`
- `CONFIG_DEBUG_INFO_DWARF4=y`
- `# CONFIG_DEBUG_INFO_BTF is not set`

Therefore BTF is disabled by the supplied stock config. Do not spend time treating `/sys/kernel/btf/vmlinux` as a likely source of the missing symbols; a read-only existence check is optional but the config already makes it unlikely.

## What this rules out

- The Mahiru 5.10.245 reports are not an exact V782 symbol/CRC source.
- The current V782 runtime inventory does not expose usable addresses.
- IKHEADERS being enabled does not imply that kheaders includes `Module.symvers`.
- The Rama982 5.10.209 custom boot image is not proof of standalone KernelSU Next LKM compatibility with stock V782.

## Best remaining read-only check on the phone

If the user can run one short read-only command, it should inspect the archive actually exposed by the running kernel and list its members without changing the device:

```sh
su -c 'ls -l /sys/kernel/kheaders.tar.xz; tar -tJf /sys/kernel/kheaders.tar.xz 2>/dev/null | grep -E "(^|/)(Module.symvers|vmlinux|System.map|include/generated/|include/config/)" | head -80'
```

This command only lists archive contents. A missing match does not affect the rest of the phone. Even if generated headers are present, this check does not create missing CRC data.

## Decision

No evidence currently justifies loading the official generic KSUN 3.4.2 LKM on stock LH7n V782. Keep the existing boot image unchanged until the exact stock V782 exports/CRCs and the LKM's complete undefined-symbol requirements have been matched.
