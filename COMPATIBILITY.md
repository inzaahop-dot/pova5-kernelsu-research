# KernelSU Next — compatibility assessment

## Целевое устройство

TECNO POVA 5 / LH7n, MediaTek MT6789, Android 14:

```text
5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497
```

Официальный проект: https://github.com/KernelSU-Next/KernelSU-Next

Конкретный способ интеграции KSUN зависит от устройства и kernel ABI. Нельзя выбирать готовый пакет только по номеру версии Linux.

## Почему совпадения версии недостаточно

Совпадение Android 14, ARM64, MT6789 и Linux 5.10.209 полезно для поиска, но не подтверждает совместимость. Требуются:

1. Точный kernel release и KMI ABI.
2. Конфигурация ядра и необходимые функции.
3. Совместимость LKM и symbol versions, если используется модульный вариант.
4. Совместимые boot/vendor_boot headers, ramdisk и DTB.
5. Соответствие vendor-разделам конкретной прошивки.
6. Подтверждение на том же устройстве и той же версии прошивки.

## OnePlus Pad Go — исследовательский кандидат, НЕ образ для TECNO

Найден файл:

`AK3_OP-PAD-GO_A14_android12-5.10.209_KSUN_33497_SuSFS_v2.4.0.zip`

Release:
https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/releases/tag/v2.4.0-r1

Прямая ссылка:
https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/releases/download/v2.4.0-r1/AK3_OP-PAD-GO_A14_android12-5.10.209_KSUN_33497_SuSFS_v2.4.0.zip

Опубликованный SHA-256:
`eb54492749b2a1220b81509dbd1cf5efce7589d8ab62555ff610f37046b42227`

Файл интересен совпадением заявленной версии Android/kernel и KSUN. Но он собран для OnePlus Pad Go, а не TECNO LH7n. Отличаются vendor-часть, DTB, конфигурация ядра и потенциально KMI/символы. **Не устанавливать на TECNO.** Допустим только анализ структуры пакета.

## Предварительная оценка

| Вариант | Статус |
|---|---|
| Интеграция KSUN в исходники ядра TECNO | Исследовать; нужны исходники и сборочная среда |
| KSUN LKM для точного ядра LH7n | Не найден / не подтверждён |
| OnePlus Pad Go 5.10.209 ZIP | Только исследовательский образец; не прошивать |
| Samsung-specific KSUN forks | Не использовать на TECNO без отдельной адаптации |
| Случайные AnyKernel3 ZIP для 5.10.209 | Не считать совместимыми по одному имени файла |

## Следующие этапы

- Найти исходники именно TECNO LH7n / MT6789 для текущей прошивки.
- Сопоставить конфигурацию ядра и KMI.
- Проверить способ интеграции KSUN для данного kernel tree.
- Подготовить воспроизводимую сборку и проверить её статически.
- Только затем обсуждать тестирование с резервной копией и планом восстановления.

Текущий статус проекта: **research-only**.


## Дополнительная проверка MillenniumOSS / Mahiru (2026-12-15)

### Наиболее релевантная находка: Mahiru Rose 5.0.2 KSUN

В опубликованных сообщениях по POVA 5 указано:

- Mahiru GKI Kernel v5.0.2 Rose.
- Вариант Main/KSUN содержит KernelSU Next 1.1.1.
- Указан SUSFS 1.5.11.
- Авторы: sekai_de_ichiban_de_ouji_sama и Miyako226.
- В списке протестированных устройств прямо указан TECNO POVA 5 (LH7n), наряду с LG8n/LG7n/X678B и другими.
- Указано требование Clang 19 для сборки.

Источники с описанием сборки и списка тестовых устройств:
- https://t.me/s/pova5series?q=%23Kernel
- https://t.me/s/gkikernel/173
- https://4pda.to/forum/index.php?showtopic=1081529&st=5500

Это существенно более релевантно, чем OnePlus Pad Go ZIP: здесь прямо заявлено тестирование на LH7n. Однако запись не подтверждает тестирование именно на прошивке `LH7n-H894LM-U-RU-250416V782`, и не заменяет проверку самого архива.

### Исходники MillenniumOSS для LH7n

- Device tree: https://github.com/MillenniumOSS/android_device_tecno_LH7n
- Device-specific kernel files (DTB/DTBO и модули): https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel
- Common prebuilt kernel tree: https://github.com/MillenniumOSS/android_device_millennium_common-kernel
- Common kernel source: https://github.com/MillenniumOSS/android_kernel_common_android12-5.10

Проверенные детали:

- В `BoardConfig.mk` для LH7n указаны boot header v4, generic kernel image, LZ4 ramdisk, отдельный DTBO и platform `mt6789`.
- Там же задано использование `device/millennium/common-kernel/chihiro/Image.gz`.
- README common prebuilt kernel tree говорит, что Chihiro предназначен для LH7n/LG7n/X678B/CK7n.
- В README указано, что Chihiro собран из ветки `chihiro-rebase` общего kernel source.
- Makefile этой ветки показывает Linux **5.10.257**, тогда как стоковый kernel данного телефона ранее зафиксирован как **5.10.209**.
- Device-specific kernel repository содержит DTB/DTBO и каталоги модулей, но не является самостоятельным исходным кодом ядра.
- В просмотренном дереве `chihiro-rebase` не обнаружен отдельный каталог KernelSU; это не доказывает отсутствие внешней интеграции в конкретном release ZIP.

### Вывод

Mahiru Rose 5.0.2 KSUN — главный найденный кандидат, поскольку опубликован как протестированный на LH7n. MillenniumOSS Chihiro — полезный источник для понимания device tree, DTB/DTBO и модулей, но его ветка 5.10.257 не совпадает с текущим стоковым 5.10.209.

**Ни один из этих фактов сам по себе не даёт разрешения прошивать пакет на текущую систему.** Сначала нужно проверить точный ZIP (его содержимое, install script, целевые разделы, kernel release и контрольную сумму) и сопоставить его с сохранёнными стоковыми образами.


## Mahiru GKI — better LH7n lead, still unverified for HiOS V782

The Mahiru v6.0 Snowdrop release publishes a distinct `Mahiru-v6.0-Snowdrop-KSUN.zip` built for Android 12 / 5.10 GKI devices. Its release notes identify KernelSU Next 1.1.1, SusFS 1.5.2+ R23, Linux 5.10.246, and AOSP Clang 19.0.1:
https://github.com/MillenniumOSS/mahiru_releases/releases/tag/v6.0-Snowdrop

A community report lists LH7n among tested devices. This makes Mahiru a more relevant candidate than a OnePlus-specific ZIP. However, the user's stock kernel is `5.10.209-android12-9`, and the target firmware is `LH7n-H894LM-U-RU-250416V782`. Community testing on the same model does not prove compatibility with this exact firmware build.

**Current decision:** do not flash yet. The exact ZIP must be inspected for its installer logic, expected partitions, kernel release assumptions, and whether it replaces boot/vendor_boot or other components. Then compare its kernel and vendor module expectations with the user's own images. The user's previously downloaded v5.0.2 Rose archive has not been available for byte-level inspection in this session.


## Rama982 kernel history — LH7n evidence vs exact 5.10.209 (2026-12-15)

A separate audit found useful historical evidence:

- Rama982 Custom Kernel + GPU OC v1.3b is explicitly listed for POVA 5 (LH7n) and Transsion MT6789; its base is Linux 5.10.201.
- Rama982 GKI v1.9 (5.10.208) is listed with LH7n in the supported-device list.
- Rama982 GKI v1.14 (5.10.214) appears in the POVA 5 community channel with the LH7n tag.
- Rama982 GKI v1.11 is indeed listed as Linux 5.10.209 and KernelSU v0.8.1, but the post describing that exact release is in the Infinix Note 30 thread and does not itself confirm LH7n support.

Sources:
- https://4pda.to/forum/index.php?showtopic=1073974&st=380
- https://4pda.to/forum/index.php?showtopic=1073974&st=880
- https://4pda.to/forum/index.php?showtopic=1073974&st=1560
- https://t.me/s/pova5series?q=%23Kernel
- https://sourceforge.net/projects/rama982/files/KERNEL/

### Compatibility conclusion

Rama982 has a documented history of kernels for LH7n/MT6789. However, the exact 5.10.209 v1.11 release is only a Linux-version match in the evidence currently available; do not label it as LH7n-compatible without direct release or device-test evidence.

The user's stock release is `LH7n-H894LM-U-RU-250416V782`, kernel `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`. None of the community reports above validates that exact firmware build.

**Status remains research-only.** No ZIP should be treated as a safe drop-in replacement based only on Linux version, device-family history, or a generic GKI label.


## Millennium LH7n GKI layout — additional evidence (2026-12-15)

The MillenniumOSS LH7n BoardConfig explicitly selects a common GKI `Image.gz`, while keeping LH7n-specific DTB/DTBO and vendor module lists as separate assets. It uses boot header v4, separate DTBO, and includes DTB in boot image. Its module metadata enumerates extensive MT6789 vendor modules, including GPU/Mali, FPSGO, cpufreq, thermal, camera, audio, modem and platform drivers.

This confirms a GKI-based community ROM layout exists for LH7n. It does **not** certify the generic 5.10.209 KSUN workflow output for stock V782. Exact KMI compatibility remains unverified until stock and candidate symbol CRCs/module requirements can be compared. Keep any generic prebuilt kernel image classified as research-only.


## KMI audit result (2026-12-15)

Public LH7n kernel-assets metadata exposes module load/dependency lists but not the symbol CRC/export data or module vermagic required for a real KMI comparison. The Millennium `android12-5.10` common branch is 5.10.260 and is distinct from the `chihiro` image selected by the LH7n BoardConfig. The known `chihiro-rebase` source line is 5.10.257, so it is relevant platform research but not a proven replacement for stock 5.10.209 V782.

Research priority: inspect the LH7n-specific `chihiro` kernel source and its KSUN integration history; retain stock V782 as the compatibility reference. Do not treat generic 5.10.209 KSUN build artifacts as compatible with LH7n.


## Millennium Chihiro source pin — corrected status (2026-12-15)

A fresh check of the latest Millennium common-prebuilt update commit `992ccd685dcec356a3348e22b679750dcef2751e` shows that its Chihiro image is pinned to source branch `chihiro-main`, commit `64f3fa590c50062bfba48099084a218be27ce7db` in `MillenniumOSS/android_kernel_common_millennium_android12-5.10`.

The pinned branch Makefile reports Linux **5.10.275**, not 5.10.209. Its fetched GKI defconfig enables KPROBES, MODULES, MODVERSIONS, CFI and full LTO. No CONFIG_KSU entry or direct KSUN integration was verified in the inspected branch/config.

The common-prebuilt README still points to the older `chihiro-rebase` branch (5.10.257), so its prose is stale relative to the later prebuilt update commit message. Treat `chihiro-main` at the pinned commit as the current verified prebuilt source lineage.

This strengthens the evidence that Millennium has an LH7n-targeted common GKI architecture, but it does not make the 5.10.275 kernel a replacement for stock V782 5.10.209. KSUN integration and exact stock KMI/module compatibility remain unverified. Research-only; do not flash.


## Additional LH7n repository check — 2026-12-15

Found `kaii-lb/device_tecno_LH7n_kernel`, but it is a device kernel-assets/header repository, not a complete kernel source tree. Its `kernel-headers/Makefile` reports 5.10.198 and `include/generated/utsrelease.h` reports `5.10.198-android12-9-00081-g409fe6c1ec1a-ab11052937`. This does not match stock V782 (5.10.209). No `Module.symvers` or `modules.symbols` was found in the repository search.

The Millennium README still describes historical Chihiro from `chihiro-rebase`; newer prebuilt update commit messages pin Chihiro to `chihiro-main` at 5.10.275. The README is stale for current prebuilt provenance, but remains useful for explaining Chihiro's intended device scope (LH7n and other devices unable to use Yuuka/MGLRU).

No public complete LH7n 5.10.209 source or V782 KMI symbol data was found in this pass. Research only; do not flash.


## Additional MT6789 source-tree comparison (2026-12-15)

Newly inspected source repositories:

- Volla MT6789 kernel: Makefile reports 5.10.160.
- Realme 10 MT6789 Android S kernel: Makefile reports 5.10.101.
- OnePlus Pad Go Android 14 branch oneplus/mt6789_u_14.0.0_onepluspad_go: Makefile reports 5.10.209.

The OnePlus repository's default Android 13 branch is a different branch and reports 5.10.168. The exact 5.10.209 result applies only to the explicitly inspected Android 14 U branch.

The OnePlus tree is a useful MT6789/5.10.209 source reference, but it is for OnePlus Pad Go. Its KSUN build workflow adds CONFIG_KSU=y externally; the inspected generic source config did not itself establish KSUN integration. A checked-in generated Module.symvers for the relevant branch was not found.

The Volla and Realme trees provide additional MT6789 driver references but are older than stock LH7n 5.10.209. Their README files are generic Android Common Kernel contribution guidance, not device-specific compatibility documentation.

**Compatibility decision unchanged:** none of these trees is proven to match TECNO LH7n stock V782. Exact Linux version and SoC family are not sufficient to validate the vendor-module KMI or device boot layout. Keep this work research-only; do not use OnePlus/Volla/Realme boot artifacts on the TECNO.


## Exact AOSP GKI 5.10.209 source tag found (2026-12-15)

The exact public common-kernel tag is now identified:

- Tag: android12-5.10.209_r00
- Commit: f5f23fd864fcc7ed2ba6176e044902afa7131e6b
- Google source: https://android.googlesource.com/kernel/common/%2B/refs/tags/android12-5.10.209_r00

A separate DuoQin Qin F25 project pins its AOSP common submodule to this exact commit and documents a GKI-based kernel build. That device is MT8786, not MT6789; its author's reported ABI comparison is not transferable as proof for POVA 5.

The same stock kernel release suffix is reported on multiple Android devices, including some MT6789 devices. This supports a shared GKI 5.10.209 / KMI generation 9 lineage, but vendor modules and board integration remain device-specific.

**Updated assessment:** the common GKI source base is no longer an unknown. The unresolved part is the TECNO LH7n-specific delta: exact local patches, stock vendor-module KMI requirements, and confirmation that the source/configuration reproduces this phone's V782 kernel ABI. KSUN research can proceed against the identified common source, but a build from it must not be treated as a validated POVA 5 kernel.


## Additional MT6789 vendor-source reference (2026-12-15)

A full MT6789 kernel source tree was found at https://github.com/Anything-at-25-00/kernel_tecno_mt6789, branch vic, head 745d1d2ffcbfc3c9622609e9f4b5e1cb480e4f3b. Its Makefile reports 5.10.243. It includes MT6789 DTS files, MediaTek driver sources, Mali/GED components, and a Millennium GKI config fragment with MT6789 platform options. The inspected DTS paths also include Xiaomi/Yunluo board-specific files; no LH7n-specific DTS was identified in the inspected paths. It is therefore a useful MT6789 driver reference, not a verified POVA 5 kernel.

Another MediaTek ALPS source repository, Anything-at-25-00/android_kernel_tecno_mt6789-test, has branch alps-mp-s0.mp1 at 5.10.101 and alps-mp-s0.mp1-merged at 5.10.205. Neither is the stock 5.10.209 source snapshot.

These findings add source references for MT6789 platform drivers, but do not change the compatibility decision: the exact AOSP GKI 5.10.209 tag is known, while TECNO LH7n V782 local changes and vendor-module KMI remain unverified. Keep all external images classified as research-only.


## Chihiro / LH7n evidence update (2026-12-15)

Millennium's common prebuilt-kernel README explicitly identifies KagamiChihiro (`chihiro/Image.gz`) as built from `android_kernel_common_android12-5.10` branch `chihiro-rebase` and intended for devices unable to handle MGLRU, listing LH7n by name. The same README says Yuuka is only confirmed stable on LG8n. The linked LH7n BoardConfig uses a common GKI kernel path while sourcing LH7n DTB/DTBO and vendor modules separately.

The inspected Chihiro source branch `chihiro-rebase` reports Linux 5.10.257 and its GKI defconfig sets a Chihiro local version. Public indexed code/commit searches did not verify `CONFIG_KSU` or KernelSU integration in that repository. This is not proof that no external patch exists.

**Compatibility decision unchanged:** Chihiro is a strong LH7n community-ROM source reference, not a verified replacement for stock V782. Its kernel version is newer than stock 5.10.209, and the stock V782 vendor-module KMI/CRC evidence is still missing. Do not treat a Chihiro image as flashable on stock HiOS.


## KMI evidence collection clarification (2026-12-15)

`Module.symvers` is normally a build output, not a standard file shipped in the running Android filesystem. With `CONFIG_MODVERSIONS=y`, module files may carry CRC metadata for the exported symbols they consume (in ELF module version metadata such as `__versions`). That provides a possible read-only route to partial KMI evidence from stock vendor modules, but it does not recreate the complete kernel export table.

A useful assessment therefore needs actual stock V782 vendor `.ko` files plus their symbol-version metadata, and a candidate kernel's corresponding export CRCs. A matching `vermagic`, kernel release string, or Linux sublevel alone is not proof of ABI compatibility. Android's documented module CRC checks and branch-specific KMI rules support this distinction:
- https://source.android.com/docs/core/architecture/kernel/loadable-kernel-modules
- https://source.android.com/docs/core/architecture/kernel/abi-monitor

Until those artifacts are available, stock-module compatibility remains unverified. Keep Chihiro and other external images classified as research-only.


## Runtime module identity and vermagic discrepancy — additional LH7n V782 evidence (2026-12-15)

The user supplied further read-only output from the stock TECNO LH7n V782 device.

### Exact file-to-loaded-module identity

GNU Build ID values extracted from each on-disk vendor module's `.note.gnu.build-id` section exactly match the bytes exposed by the corresponding loaded module at `/sys/module/<name>/notes/.note.gnu.build-id`:

| Module | GNU Build ID |
|---|---|
| `mali_kbase_mt6789` | `c875c0153ea19dcf28ce8da0486c7f837db411fd` |
| `ged` | `478b549d8ef4e96c739b69ed43ffb27fe45119e8` |
| `fpsgo` | `abeed4663c224659cee2fad05b9161d8ce07c8f5` |
| `mtk_fpsgo` | `e882540f39bda581a5f29bbc7805ac00ff9ebb65` |
| `cpufreq_sugov_ext` | `88a5cf3fe2e9e9e7b9f5922cc4ffbc56a40ba6d1` |

For `mali_kbase_mt6789`, the on-disk `srcversion` also exactly matches `/sys/module/mali_kbase_mt6789/srcversion`:
`533BB7E5866E52F63B9ACCB`.

This strongly confirms that the five currently loaded modules are the same binaries as the five files inspected under `/vendor_dlkm/lib/modules`; the alternate-module-copy explanation is not supported for these modules.

### Loader path and dependency handling

The stock init configuration establishes this path:

1. `/vendor/etc/init/hw/init.mtkgki.rc` starts `/vendor/bin/init.insmod.sh`.
2. `ro.hardware=mt6789` selects `/vendor/etc/init.insmod.mt6789.cfg`.
3. That config contains `modprobe|*` followed by `setprop|vendor.all.modules.ready`.
4. The script runs Android `modprobe -a -d /vendor/lib/modules` using `modules.load`.
5. `/vendor/lib/modules` is a symlink to `/vendor_dlkm/lib/modules`.
6. The Android `toolbox` modprobe dry-run resolves hard dependencies for Mali, FPSGO and cpufreq modules, although it warns that some `modules.alias` and `modules.softdep` lines do not match its parser's expected format.

### What remains unexplained

- Running kernel release: `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`.
- On-disk and confirmed-loaded modules report vermagic release prefix: `5.10.209-android12-9-03722-g174995868616-dirty`.
- `CONFIG_MODVERSIONS=y` and `CONFIG_TRIM_UNUSED_KSYMS=y`.
- `CONFIG_MODULE_FORCE_LOAD` is not set.
- The five modules contain `__versions` sections.
- Their loaded sysfs section listings expose names such as `__kcrctab` and `__ksymtab`, but the collected output does not provide a usable kernel-wide export CRC table.
- No `Module.symvers` was found in the live kernel-header archive.
- `/proc/kallsyms` shows `module_layout` and related symbol-table entries, but the attempted search did not expose `__crc_*` entries.
- The module-load log query returned no relevant messages.

### Assessment

The runtime observation is now stronger than a name-only module check: exact GNU Build IDs match between the inspected disk files and the loaded modules. Therefore the stock MTK module loader is demonstrably accepting these exact vendor binaries despite their differing vermagic release suffix.

The reason is still unknown. The available evidence does not establish whether the discrepancy is handled by a vendor-modified kernel module loader, a special compatibility behavior, or another implementation detail. The toolbox modprobe script itself only resolves and loads modules; the displayed script does not explain the kernel's vermagic decision.

This observation must not be generalized to arbitrary third-party kernels. It does not prove that the module CRCs match a candidate kernel, that all vendor modules are compatible, or that a KSUN-integrated kernel can preserve the stock vendor ABI.

**Compatibility status remains research-only.** No module was loaded/unloaded manually, no kernel was modified or built, and no partition was written or flashed.


## Correction: why stock vendor modules load with a different vermagic release string (2026-12-15)

The earlier runtime observation is explained by standard Linux/Android 5.10 module-loader behavior; a MediaTek-specific bypass is not required to explain it.

In the Linux 5.10 `kernel/module.c` implementation, when `CONFIG_MODVERSIONS` is enabled, `same_magic()` receives whether the module has CRC version metadata. If the module has CRCs, it advances both vermagic strings to the first space before comparing them. The kernel release portion is therefore ignored, while the remaining flags/architecture suffix must still match. The module loader separately checks the CRC for `module_layout` and checks CRCs for imported exported symbols when available.

Source inspected:
- Android Common Kernel 5.10 module loader: https://android.googlesource.com/kernel/common/%2B/refs/heads/upstream-linux-5.10.y/kernel/module.c
- Relevant source lines in the fetched page: `same_magic()`, `check_modinfo()`, `check_modstruct_version()`, and `check_version()`.
- Android's module documentation describes the CRC comparison performed with `CONFIG_MODVERSIONS`: https://source.android.com/docs/core/architecture/kernel/loadable-kernel-modules

### Applied to this device

The stock LH7n evidence shows:
- `CONFIG_MODVERSIONS=y`.
- All five inspected vendor modules contain a `__versions` section.
- Their vermagic suffix after the release string is `SMP preempt mod_unload modversions aarch64`, matching the running kernel's reported module flags.
- The five exact files are confirmed as loaded by matching GNU Build IDs between disk and `/sys/module/<name>/notes/.note.gnu.build-id`.

This explains why the different release prefixes do not prevent these modules from loading. `CONFIG_MODULE_FORCE_LOAD` is not needed merely to tolerate that release-prefix difference when the module has CRC metadata.

### Remaining limits

This does not mean release strings are universally irrelevant, nor does it mean an arbitrary 5.10 kernel can use these modules. The kernel still needs compatible exported symbols and CRCs, plus the required platform configuration and drivers. Successful loading on the current stock kernel is evidence for this exact kernel/module combination only.

The exact stock V782 export-CRC table is still unavailable, so a complete independent KMI comparison against a candidate kernel has not been performed. No module was manually loaded or unloaded; no kernel or partition was modified.


## Module-version checks: precise scope of what successful loading proves (2026-12-15)

The Android Common Kernel 5.10 `kernel/module.c` implementation was checked directly:
https://android.googlesource.com/kernel/common/%2B/refs/heads/upstream-linux-5.10.y/kernel/module.c

Relevant functions:
- `same_magic()`: when the module has CRC metadata, skips the release-string prefix and compares the remaining vermagic flags.
- `check_modstruct_version()`: checks the module's `module_layout` CRC against the running kernel.
- `check_version()`: compares a module's recorded CRC against the kernel's CRC for a symbol when that kernel symbol has a CRC. If the kernel has no CRC for that symbol, this implementation accepts it; if no matching version record exists in the module, it warns and accepts.

### Careful interpretation for LH7n

Because the five confirmed-loaded modules contain `__versions`, and the running kernel reports `CONFIG_MODVERSIONS=y`, their successful load is evidence that the loader accepted their `module_layout` CRC and did not encounter a rejecting CRC mismatch for symbols it actually checked.

Do **not** overstate this as proof that every imported symbol was independently CRC-verified: the Linux 5.10 implementation explicitly allows symbols without an exported kernel CRC, and warns/continues if a version record is absent. Nor does successful loading establish runtime behavioral correctness of every driver path.

The evidence therefore supports:
1. The release-prefix difference is expected under this standard `CONFIG_MODVERSIONS` behavior when CRC metadata is present.
2. The five modules passed the stock kernel's module-loader checks.
3. This is strong compatibility evidence for those exact module binaries against the currently running stock kernel.
4. It is not a full KMI export-table dump, a complete ABI proof, or evidence that a different candidate kernel will accept them.

This qualification supersedes any broader wording elsewhere in this audit that could be read as saying every imported symbol CRC was necessarily checked.


## Shared stock release string across unrelated OEM devices (2026-12-15)

A GitHub code search for the exact stock release suffix `g7c6bbcca33e1` found the same complete release string reported for several unrelated products, including:
- TECNO CK8n (reported in an LSPosed support discussion; different platform/device from LH7n): https://github.com/LSPosed/LSPrivilege/discussions/504
- Lenovo Tab M10 4th Gen / Tab Plus 2024 (listed in an OEM kernel-version inventory): https://github.com/luigimak/oem-kernel-build-version/blob/146567f30e66b22258dee2dab01dc049269cb934/data/lenovo.md
- Motorola PAROS / XT2437-4 (same inventory): https://github.com/luigimak/oem-kernel-build-version/blob/146567f30e66b22258dee2dab01dc049269cb934/data/motorola.md
- A separate DuoQin MT8786 project also records this stock release string and explicitly distinguishes it from the exact AOSP tag commit suffix: https://github.com/xerootg/linux-duoqin-f25pro

### Interpretation

The release string `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497` is not unique to TECNO LH7n. It appears to be a reused Android 12 GKI 5.10.209 release/build lineage across multiple OEM products. This supports using the AOSP `android12-5.10.209_r00` tag as a common-kernel research baseline.

The DuoQin project's statement that its stock suffix is an OEM-local tree 16 commits ahead of the AOSP tag is a project-author interpretation for that device; it is not proof of TECNO's exact source delta. No public commit matching `g7c6bbcca33e1` was identified in this search, and no TECNO LH7n V782 local patch set was found.

Therefore the shared release string narrows the common GKI lineage, but it does not identify the exact vendor source snapshot or establish identical KMI across devices. Keep the TECNO-specific KMI and vendor integration unresolved until matching build outputs or source are found.


## Дополнительная проверка TWRP device tree для LH7n (2026-12-15)

Проверен файл:
https://github.com/twrpdtgen/android_device_tecno_TECNO-LH7n/blob/c494b98ee2e655622af8e36a45d016e075d4980b/BoardConfig.mk

В нём одновременно указаны:
- `TARGET_KERNEL_CONFIG := TECNO-LH7n_defconfig`
- `TARGET_KERNEL_SOURCE := kernel/tecno/TECNO-LH7n`
- ниже включён `TARGET_FORCE_PREBUILT_KERNEL := true`
- при этом `TARGET_PREBUILT_KERNEL` указывает на `device/tecno/TECNO-LH7n/prebuilt/kernel`, а DTB берётся из отдельного prebuilt-файла.

Это важно трактовать аккуратно: наличие переменной `TARGET_KERNEL_SOURCE` в BoardConfig **не доказывает**, что репозиторий содержит исходники ядра или что сборка действительно компилирует их. В данном файле явно включён режим prebuilt kernel, поэтому указанные source/config переменные сами по себе не подтверждают доступность `kernel/tecno/TECNO-LH7n`.

Повторный GitHub code search по:
- `TECNO-LH7n_defconfig`
- `kernel/tecno/TECNO-LH7n`
- `TECNO-LH7n Image.gz`

не обнаружил отдельного публичного исходного дерева LH7n с этими файлами. Поиск ограничен доступной индексацией GitHub и не доказывает, что такого дерева нигде не существует.

Также проверена организация `Transsion-MT6789-Resources`: она архивирована; среди найденных репозиториев есть prebuilt kernel assets и device trees для ряда Infinix MT6789, но отдельного LH7n полного kernel source в её списке не видно:
https://github.com/Transsion-MT6789-Resources

### Обновлённый вывод

Публично подтверждённая картина пока такая:
1. Для LH7n есть device tree, отдельные DTB/DTBO и vendor module assets.
2. Для community ROM используется общий GKI kernel image Chihiro, а не доказанная локальная сборка из отдельного LH7n kernel source.
3. TWRP BoardConfig содержит source-путь как настройку, но принудительно выбирает prebuilt kernel.
4. Точный TECNO/Transsion source delta для stock V782 и полная таблица KMI/CRC по-прежнему не найдены.

**Статус: research-only.** Эти находки не подтверждают совместимость стороннего ядра с HiOS V782 и не меняют запрет на использование чужих boot/kernel образов как готовой замены.


## Свежие community-ROM предупреждения о замене ядра (2026-12-15)

Проверены опубликованные описания сборок именно для TECNO POVA 5 (LH7n):

- haloUI 1.0 Abydos / Android 17: в примечаниях указано **"Do NOT replace the kernel"**. Источник: https://4pda.to/forum/index.php?showtopic=1081529&st=6520
- AxionOS 2.5 / Android 16: в примечаниях указано, что нельзя заменять kernel, иначе перестаёт работать hotspot. Источник: https://t.me/s/pova5series/281

### Значение для исследования

Это практические предупреждения авторов community-ROM для LH7n: конкретный kernel build является частью проверенной комбинации ROM/vendor/kernel. Они не доказывают, что на стоковой HiOS V782 замена ядра обязательно сломает hotspot, и не являются тестом KSUN. Но они подтверждают, что перенос ядра между разными сборками нельзя считать нейтральной заменой даже при совпадении модели телефона.

Следствие для проекта:
- Не использовать kernel image из haloUI/AxionOS как готовую замену ядра HiOS.
- Не переносить Chihiro/Mahiru prebuilt на V782 без отдельного подтверждения ABI и vendor-модулей.
- Рассматривать KSUN как отдельную интеграционную задачу для точной базы V782, а не как поиск ZIP с похожим номером Linux.

Статус остаётся **research-only**; никаких установочных действий не выполнялось.



## Exact-release and source-repository cross-check (2026-12-15)

A fresh global GitHub code search for the exact stock kernel suffix `g7c6bbcca33e1` found further references, but no matching TECNO LH7n kernel source commit.

### Same release string is not a device-source identifier

The full release string `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497` also appears in public records for Lenovo Tab M10 4th Gen / Tab Plus 2024 and Motorola PAROS, as well as in a DuoQin MT8786 project. These are unrelated devices/platforms. This reinforces that the release string identifies a shared GKI build lineage, not a unique TECNO source repository or board configuration.

### Correction on the public MT6789 source candidate

The repository `Anything-at-25-00/kernel_tecno_mt6789` is a fork of `xiaomi-mt6789-devs/kernel_xiaomi-yunluo`; GitHub metadata describes it as kernel source for Redmi Pad. Its inspected `vic` branch reports Linux 5.10.243. It is therefore a Xiaomi/Yunluo-derived MT6789 source reference, not a confirmed TECNO LH7n source tree. Its MT6789 drivers may be useful for comparative research, but neither its kernel image nor board configuration can be treated as suitable for POVA 5.

### Millennium LH7n assets: device-specific binaries, not stock V782 source

The current public Millennium LH7n kernel-assets repository contains separate `dtb/`, `dtbo.img`, `ramdisk/`, and `vendor_dlkm/` assets, including a large set of MT6789 modules. The LH7n BoardConfig selects a common Chihiro `Image.gz` while sourcing device DTB/DTBO and module lists from the LH7n assets repository. This is evidence of a community-ROM build layout, not proof that those binaries match the user's stock HiOS 14 V782 firmware. File presence and similar sizes do not establish binary identity.

### Updated conclusion

- Exact AOSP common GKI 5.10.209 tag is known.
- A public MT6789 5.10.243 source candidate exists, but it is Redmi Pad/Xiaomi-derived.
- Millennium publishes LH7n-specific DTB/DTBO and vendor module assets for its community-ROM build, but not a verified stock V782 kernel source snapshot.
- No public commit or source archive matching TECNO's exact stock release hash and local patch set was identified in this pass.

The user's active system remains stock HiOS 14 V782 with root only; no custom ROM is installed. All findings remain static research. Do not flash external images or alter boot/vendor_boot/DTB/DTBO.



## Mahiru Rose 5.0.2 source-lineage audit (2026-12-15)

### LH7n testing claim

The archived Mahiru v5.0.2 Rose announcement identifies the Main variant as KernelSU Next + SusFS, names KernelSU Next 1.1.1 and SusFS 1.5.11, and lists LH7n among tested devices. This is a meaningful model-level test claim, but the post does not identify the exact HiOS build or stock firmware fingerprint used for that test.

Sources:
- https://t.me/s/gkikernel/173
- https://t.me/s/pova5series?q=%23Kernel
- https://4pda.to/forum/index.php?showtopic=1081529&st=5500

### Public source repository status

The official Mahiru releases repository README says it is release-only and points to `MillenniumOSS/android_kernel_common_android12-5.10` for source:
https://github.com/MillenniumOSS/mahiru_releases

The source repository's public branch list includes:
- `mahiru-snowdrop-release` at `092b8001a3665b309a91fb0dd712492634167d1c`
- `mahiru-6-snowdrop-release` at `c060dcca508c4997a04c1833433b157dd221b1e6`
- `mahiru-6-snowdrop-dev` at `4f7b98c5235eef2fb38b500223ebbc3bfdb4da71`

These are Snowdrop-era branches, not demonstrated source refs for Rose 5.0.2. The release repo is archived/read-only. Its current visible release metadata is for later Snowdrop builds, so it cannot be used to establish the exact Rose 5.0.2 binary/source relationship.

### KSUN source integration search

A read-only search of the public Millennium common-kernel repository for `KSU`, `KernelSU`, `drivers/kernelsu`, and `susfs` returned no indexed code results or commits for those search terms. The repository tree is large and GitHub's recursive tree response is truncated, so this is not proof that no related source exists. It does mean the exact Rose 5.0.2 KSUN patch set and commit cannot currently be pinned from the inspected public metadata.

### Current assessment for stock HiOS 14 V782

- Confirmed: Mahiru Rose 5.0.2 Main was publicly described as KSUN + SusFS and LH7n-tested.
- Not confirmed: the LH7n test used stock HiOS 14, and specifically firmware `LH7n-H894LM-U-RU-250416V782`.
- Not confirmed: the Rose 5.0.2 release's exact kernel commit, build config, DTB/DTBO pairing, and vendor-module expectations.
- Not confirmed: whether the user's existing Magisk Alpha root and the exact stock V782 vendor module set were retained in the reported test.
- The later Snowdrop source branches must not be retroactively treated as the source for Rose 5.0.2.

Conclusion: Mahiru Rose 5.0.2 remains the strongest public evidence of LH7n model testing, but it is not a verified compatibility match for stock HiOS V782. Keep the project at static research only; do not alter boot, vendor_boot, DTB, DTBO, or installed modules.



## Mahiru Rose 5.0.2 vs later Snowdrop source: provenance check (2026-12-15)

The Mahiru v5.0.2 Rose announcement is strong model-level evidence: it explicitly lists LH7n among tested devices and says the Main variant contains KernelSU Next 1.1.1 + SusFS 1.5.11. It also specifies Clang 19. This is a community test claim for the model family, not a confirmed test on stock HiOS V782.

### Release archive and source-history findings

- The public `MillenniumOSS/mahiru_releases` repository is archived/read-only and describes itself as release-only; it points to the common kernel source repository for source code.
- The archived release repository no longer exposes a `v5.0.2-Rose` GitHub release through the Releases API. The historical Telegram announcement remains evidence that the build existed, but its actual asset and installer contents have not been independently inspected in this audit.
- The currently visible common-kernel source branches include `mahiru-snowdrop-release`, `mahiru-6-snowdrop-release`, and related Snowdrop branches. The old Rose branch name is not present in the current branch list.
- The currently visible `mahiru-snowdrop-release` branch is a different later code line: its Makefile is Linux **5.10.251**, and its GKI defconfig localversion identifies `Mahiru-v26.0.2-Snowdrop-MillenniumTeam`. It must not be conflated with Rose 5.0.2.
- The current v26.0.2 Snowdrop GitHub release exposes Main (Vanilla/no-root) and KWS (KowSU) assets. Its release notes say it was rebased from android12-5.10-lts and compiled with AOSP Clang 12.0.5. This is not the old Rose KSUN package and is not a replacement candidate for the user's stock kernel.
- The inspected v26.0.2 GKI defconfig includes KPROBES, MODULES, MODULE_UNLOAD and MODVERSIONS, but those generic config capabilities do not prove compatibility with LH7n vendor modules or HiOS V782. The config itself is for a later 5.10.251-based Snowdrop line.

### What can and cannot be concluded

1. **Confirmed from announcement:** Mahiru Rose 5.0.2 Main was advertised with KSUN 1.1.1 and SusFS 1.5.11, with LH7n listed among tested devices.
2. **Not confirmed:** whether that testing used stock HiOS, which exact LH7n firmware build was used, and whether the tested environment matches `LH7n-H894LM-U-RU-250416V782`.
3. **Not independently inspected:** the user's previously downloaded `Mahiru-v5.0.2-Rose-KSUN.zip` bytes, installer logic, target partitions, embedded kernel release, DTB/DTBO, and hash.
4. **Do not substitute:** later Snowdrop Main/KWS assets are distinct versions and root implementations; the current KWS asset uses KowSU, while Main is described as vanilla/no-root.

### Research status

Mahiru Rose 5.0.2 remains the strongest public community-test lead for LH7n, but cannot be certified for stock HiOS V782. The next useful evidence would be the original Rose release metadata/source commit and a byte-level read-only inspection of the exact archive already held by the user. No install or device modification is part of this audit.


## Runtime audit update — Mahiru v6.0 Snowdrop vs stock LH7n V782 (2026-12-15)

### User-provided stock device identity

- Device: `TECNO-LH7n`
- SoC platform: `mt6789`
- Firmware fingerprint: `TECNO/LH7n-RU/TECNO-LH7n:14/UP1A.231005.007/250416V782:user/release-keys`
- Stock kernel: `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`
- Stock kernel build timestamp: Fri Jun 28 13:58:53 UTC 2024
- Architecture: AArch64

### Mahiru v6.0 archive inspection

User inspected `Mahiru-v6.0-Snowdrop-KSUN.zip` locally without installing it.

- SHA-256: `5c135dbbae3281b9ad15b94bd6f8c6eab6e5a88ceb8f5e3eb38590b7eafe1468`
- AnyKernel3 payload contains a raw `Image` (38,816,676 bytes).
- Embedded kernel release: `5.10.246-Mahiru-v6.0-Snowdrop-MillenniumTeam+`
- Build compiler: Android Clang 19.0.1 / LLD 19.0.1
- Build timestamp: Thu Nov 20 13:34:10 UTC 2025
- Embedded strings include KernelSU messages, supporting that KernelSU code is present in the image.
- Another embedded base/build string is `5.10.198-android12-9-00019-g6efebf1322d6-ab11471183`; this is not the stock LH7n release identity and must not be interpreted as a device compatibility certificate.
- The archive's `anykernel.sh` sets `BLOCK=boot`, `IS_SLOT_DEVICE=1`, `do.devicecheck=0`, `do.modules=0`, `do.systemless=1`, and invokes `split_boot` followed by `flash_boot`.
- Device checking is explicitly disabled. The installer does not validate LH7n or V782 before targeting boot.
- `do.modules=0` means this installer does not install a replacement vendor-module set from the archive. Existing vendor modules would therefore remain a key compatibility dependency.

### Stock runtime module and configuration evidence

User supplied `/proc/modules` output showing a large loaded MediaTek/Transsion vendor stack, including:

- GPU/performance: `mali_kbase_mt6789`, `ged`, `fpsgo`, `mtk_fpsgo`, `mtk_gpufreq_mt6789`, `mtk_cm_mgr_mt6789`, `cpufreq_sugov_ext`
- Connectivity: `wlan_drv_gen4m_6789`, `wmt_drv`, `bt_drv_connac1x`, `gps_drv_stp`
- Camera: `camera_isp`, `camera_dip_isp6s`, `imgsensor_isp6s`, related sensor/AF modules
- Display/touch: `mediatek_drm`, `ft8726_fhdp_dsi_vdo_dsc_tm_tm_120hz_lh7n`, `ili7807s_fhdp_dsi_vdo_dsc_txd_boe_120hz_lh7n`, `transsion_touch`
- Audio, modem, charging, thermal, memory/IOMMU and TrustZone modules specific to the MT6789/Transsion platform.

The user also confirmed:
- `CONFIG_MODULES=y`
- `CONFIG_MODVERSIONS=y`
- `CONFIG_KPROBES=y`
- `CONFIG_KALLSYMS=y`

### Interpretation

The Mahiru archive is a genuine ARM64 5.10.246 kernel image with KernelSU-related code, and community reports list LH7n as tested. However, the ZIP's installer disables device checking and writes the image to the boot partition on an A/B device. It does not provide an LH7n-specific module replacement set. The stock V782 runtime depends on many proprietary MediaTek/Transsion modules, while `CONFIG_MODVERSIONS=y` makes symbol-version compatibility relevant.

The archive's embedded `5.10.198-android12-9-00019` string is not equivalent to the user's `5.10.209-android12-9-00016` stock build identity. The exact KMI/export CRC compatibility between Mahiru 5.10.246 and the V782 vendor modules has not been established. Same device-family testing is useful evidence but does not prove compatibility with this exact firmware.

**Decision: research-only; do not flash Mahiru v6.0 on stock V782 based on current evidence.** Continue with read-only collection of stock vendor module ELF metadata/CRC requirements and candidate kernel export information. No device partitions have been modified.


## Cross-OEM kernel release lineage re-check (2026-12-16)

A fresh global GitHub code search for the full release suffix `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497` found it reported on multiple unrelated products, including:

- TECNO LH7n (this project’s stock identity).
- Infinix devices using MT6789, including NOTE 30 / HOT 40 Pro / NOTE 40 records: https://specdeviceinfo.com/devices/infinix/infinix-x6833b-105949/ ; https://specdeviceinfo.com/devices/infinix/infinix-x6837-105707/ ; https://specdeviceinfo.com/devices/infinix/infinix-x6853-104336/
- Lenovo Tab M10 4th Gen / Tab Plus 2024 and Motorola PAROS / XT2437-4 in an OEM kernel-version inventory: https://github.com/luigimak/oem-kernel-build-version/blob/acb05ebe3b9dafb94e199c29d3a87c48e8ab090f/data/lenovo.md ; https://github.com/luigimak/oem-kernel-build-version/blob/acb05ebe3b9dafb94e199c29d3a87c48e8ab090f/data/motorola.md
- DuoQin F25 Pro / MT8786 project: https://github.com/xerootg/linux-duoqin-f25pro

ApexSU documentation also uses the `5.10.209-android12-9-00016-g7c6bbcca33e1` pattern as a generic GKI/LKM eligibility example: https://github.com/qrjhamron/ApexSU/blob/516e340c527fcc0cd01b86a1303097d5c0dcd02f/website/docs/guide/installation.md. This is a product's coarse eligibility heuristic, not evidence that a specific LKM has matching imports, exports, CRCs, or vendor ABI on this TECNO build.

### Updated interpretation

The suffix is strong evidence of a shared Android 12 GKI 5.10.209 generation/build lineage. It is not a unique identifier for TECNO's complete kernel source tree. Even where MT6789 is shared (TECNO/Infinix), device-specific vendor patches, exported symbol sets, configuration, and module CRC requirements can differ. The exact AOSP common tag remains a useful baseline, but the TECNO-specific delta and V782 export/CRC set remain unknown.

No public commit matching `g7c6bbcca33e1` or a complete stock LH7n V782 `Module.symvers` was identified in this pass. Dropbox search for `Module.symvers`, `System.map`, `vmlinux`, and related phrases also returned no matching file. This is a search result, not proof that no copy exists in a nested archive or elsewhere in the account.

**Decision unchanged:** do not infer KSUN LKM compatibility from the shared release string, GKI label, or generic manager eligibility. Continue to treat the stock V782 LKM route as unverified. No module was loaded and no device settings or partitions were changed.
