# LH7n / KernelSU Next LKM — дополнительный аудит (2026-12-16)

Статус: исследование исходников и публичных артефактов. Совместимый с заводской HiOS V782 модуль не подтверждён. Никаких действий на телефоне не выполнялось.

## 1. Новая подтверждённая зацепка: публичная сборочная база именно LH7n

Публичный device tree MillenniumOSS:
- https://github.com/MillenniumOSS/android_device_tecno_LH7n/tree/lineage-24.0

В его `BoardConfig.mk` подтверждены:
- `TARGET_BOARD_PLATFORM := mt6789`;
- `LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz`;
- модули vendor_dlkm и ramdisk берутся из отдельного репозитория `android_device_tecno_LH7n-kernel`;
- `TARGET_KERNEL_SOURCE` указывает на common-kernel headers.

Репозиторий с device-specific kernel payloads:
- https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel/tree/sixteen-mck

В нём есть каталоги `ramdisk`, `vendor_dlkm`, DTB и DTBO; `vendor_dlkm/modules.load` содержит MT6789/Transsion-модули, включая GPU/FPSGO/thermal/audio-драйверы.

Общий kernel prebuilt:
- https://github.com/MillenniumOSS/android_device_millennium_common-kernel
- README прямо указывает, что Chihiro предназначен в том числе для LH7n.

**Ограничение:** это архитектура community-ROM, не исходники заводского ядра V782. Device tree использует Chihiro GKI image, а не stock HiOS kernel.

## 2. Chihiro не совпадает с заводским ядром

Публичный Chihiro source:
- https://github.com/MillenniumOSS/android_kernel_common_android12-5.10/tree/chihiro-rebase

Ветка `chihiro-rebase` имеет `SUBLEVEL = 257` (Linux 5.10.257), тогда как stock LH7n V782 работает на 5.10.209. Ветка `chihiro-main` имеет 5.10.260.

Chihiro `gki_defconfig` включает:
- `CONFIG_KPROBES=y`;
- `CONFIG_MODULES=y`;
- `CONFIG_MODVERSIONS=y`;
- `CONFIG_EXT4_FS=y`;
- `CONFIG_KALLSYMS_ALL=y`;
- CFI и Clang LTO.

Его build config включает MTK и Transsion KMI symbol lists, `TRIM_NONLISTED_KMI=1` и `KMI_ENFORCED=1`. Это подтверждает, что Chihiro строится как GKI/KMI-ориентированная база, но не доказывает совпадение ABI с stock V782.

## 3. Что на самом деле делает официальный KSUN LKM workflow

Исходники KernelSU Next:
- https://github.com/KernelSU-Next/KernelSU-Next
- https://github.com/KernelSU-Next/KernelSU-Next/blob/v3.4.2/.github/workflows/ddk-lkm-ksu.yml
- https://github.com/KernelSU-Next/KernelSU-Next/blob/dev/kernel/Kconfig
- https://github.com/KernelSU-Next/KernelSU-Next/blob/dev/kernel/tools/check_symbol.c

Kconfig объявляет `KSU` как `tristate`, с зависимостями `KPROBES && EXT4_FS`; режим сборки модуля — `CONFIG_KSU=m`.

Официальный CI для `android12-5.10`:
- собирает `kernelsu.ko` в общем DDK-контейнере для KMI;
- использует `CONFIG_KSU=m CC=clang make`;
- не собирает модуль против исходников/конфига конкретного TECNO LH7n;
- не проверяет stock LH7n `Module.symvers` и vendor module CRC.

Скрипт `check_symbol.c` проверяет, что ELF-модуль содержит секцию `__versions` нулевого размера и что имена неопределённых символов находятся в таблице символов переданного `vmlinux`. Он не сравнивает CRC с заводским V782 и не доказывает, что каждый символ разрешён к экспорту именно в stock LH7n. Это полезная предварительная проверка, но не device-specific ABI validation.

## 4. Важное уточнение по vermagic

Нельзя считать, что различие только в первой части vermagic автоматически делает модуль несовместимым.

В Linux 5.10 при `CONFIG_MODVERSIONS` функция `same_magic()` игнорирует часть строки vermagic до первого пробела, если у модуля присутствует секция `__versions`. Затем проверка версии символа использует CRC, если соответствующая запись присутствует. См. исходник:
- https://android.googlesource.com/kernel/common/+/refs/heads/upstream-linux-5.10.y/kernel/module.c

Следовательно:
- отличие `5.10.209...` от `5.10.252-dirty` само по себе ещё не доказывает отказ;
- одинаковый суффикс флагов vermagic также не доказывает совместимость;
- нужны сведения о секции `__versions`, экспортируемых символах и реальных CRC;
- пустая секция `__versions` не является проверкой совпадения CRC.

Это уточняет прежнее заключение: несовпадение номера ядра в vermagic — не самостоятельный окончательный вердикт.

## 5. Что остаётся неизвестным для stock V782

Не найдено публичного подтверждения наличия полного набора артефактов именно для заводского LH7n V782:
- точного исходного дерева, соответствующего stock release `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`;
- stock `vmlinux` с полной таблицей символов;
- stock `Module.symvers` / CRC для сборки внешнего модуля;
- точного resolved .config и ABI symbol list для этой сборки;
- проверки всех undefined imports KSUN против экспортов stock vmlinux и их CRC.

AOSP/Chihiro/OnePlus источники полезны как ориентиры, но не заменяют эти данные.

## 6. Вердикт

| Уровень | Результат |
|---|---|
| Source-level feasibility | Да: базовые KSU prerequisites присутствуют в сообщённом stock config |
| Существование KSUN LKM для KMI android12-5.10 | Да |
| Сборка против общего KMI | Да, это делает официальный CI |
| Сборка против точного stock LH7n V782 ABI | Не подтверждена |
| Совместимость бинарника с экспортами/CRC stock LH7n | Не подтверждена |
| Runtime-проверка на LH7n | Не проводилась |

**Итог:** направление LKM технически правдоподобно, но сейчас нет оснований объявлять официальный `android12-5.10` бинарник совместимым с заводским ядром POVA 5. Chihiro — наиболее сильная LH7n-ориентированная публичная база, однако его ядро новее stock на 48 patchlevel и предназначено для community-ROM. Не использовать чужие образы или модули как готовое решение для V782.

## Источники по общим правилам ABI/KMI

- Android stable KMI: https://source.android.com/docs/core/architecture/kernel/stable-kmi
- Android ABI monitoring: https://source.android.com/docs/core/architecture/kernel/abi-monitor
- Linux external modules / Module.symvers: https://docs.kernel.org/kbuild/modules.html
- KernelSU installation/LKM description: https://github.com/tiann/KernelSU/blob/main/website/docs/guide/installation.md


## 7. MillenniumOSS vendor_dlkm binary spot-check (2026-12-16)

Four actual ELF modules were fetched from the public `android_device_tecno_LH7n-kernel` repository, branch `sixteen-mck`, and parsed locally without loading them:

| Module | Size | `__versions` entries | `vermagic` |
|---|---:|---:|---|
| `zram.ko` | 239,944 B | 181 | Exact reported stock-module string |
| `zsmalloc.ko` | 82,264 B | 60 | Exact reported stock-module string |
| `archcounter_timesync.ko` | 20,640 B | 10 | Exact reported stock-module string |
| `transsion_resmonitor.ko` | 53,408 B | 54 | Exact reported stock-module string |

All four contain a non-empty `__versions` section. Example observed CRCs include:
- `module_layout`: `0x7c24b32d`
- `memcpy`: `0x4829a47e`
- `__stack_chk_guard`: `0x8f678b07`
- `__stack_chk_fail`: `0x98a9d10c`

The exact vermagic string is:
`5.10.209-android12-9-03722-g174995868616-dirty SMP preempt mod_unload modversions aarch64`.

This independently confirms that the public MillenniumOSS module payload has the same vermagic identity as the vendor modules listed in the user's V782 diagnostics. It strengthens the conclusion that this payload is built for the same LH7n 5.10.209 vendor-module ABI family. It does **not** prove the modules are byte-for-byte identical to the user's installed modules, nor that the MillenniumOSS kernel image or KSUN LKM is compatible with stock V782.

The repository's precomputed partial CRC dataset covers 198 modules, 12,140 observed records and 2,734 unique symbol/CRC pairs. These are CRCs of symbols imported by those modules, not a complete export table or a substitute for the exact stock `Module.symvers`.

## Updated assessment

- **Confirmed:** four actual MillenniumOSS vendor modules have the exact vermagic string reported for the user's stock vendor modules and contain CRC records.
- **Strong ABI-family evidence:** the public payload belongs to the same 5.10.209 / Android 12-9 vendor-module ABI family as the stock LH7n module inventory.
- **Still unproven:** exact binary identity with installed stock modules; kernel export-provider mapping; all 243 KSUN undefined imports; KSUN CRC compatibility; runtime compatibility.
- **No change to the safety verdict:** research only. No modules loaded, no security settings changed, and no boot or partition writes performed.


## 8. KSUN CI artifact import-name overlap check (2026-12-16)

Downloaded GitHub Actions artifact `16909075127` from `KernelSU-Next/KernelSU-Next` (file `android12-5.10_kernelsu.ko`, 566,248 bytes) and inspected the ELF statically.

Observed:
- ELF64 AArch64 relocatable module.
- 243 unique non-empty undefined symbol names.
- `vermagic=5.10.252-dirty SMP preempt mod_unload modversions aarch64`.
- `__versions` section is present but has size **0 bytes**; the module contains no imported-symbol CRC records.
- Compared its 243 undefined symbol names with the partial CRC observations reconstructed from 198 LH7n vendor modules (12,140 observed version records; 2,734 unique symbol/CRC pairs).
- 114 of 243 KSUN undefined symbol names occur in that vendor-module observation dataset; 129 do not occur in this sample.

Interpretation and limitations:
- The 114-name overlap is evidence that the symbol names are used by modules from the same broad LH7n 5.10.209 ABI family. It is **not** proof that each name is exported by the kernel: an observed import may be provided by another module, and this dataset does not identify export providers.
- The 129 names without observations are **unknown**, not proven missing from the kernel.
- Since this KSUN artifact has an empty `__versions` section, no KSUN-expected CRC values can be compared with the LH7n observations. The CRC dataset is not the original stock `Module.symvers`.
- Its 5.10.252 vermagic differs from stock V782's 5.10.209 vermagic. Upstream loader code has a vermagic-rewrite retry path, but that does not establish symbol availability, ABI compatibility, or safe operation on this device.
- This remains a static compatibility investigation only. No module was loaded and no device settings were changed.

Conclusion: the overlap is useful partial evidence, but **KernelSU-Next LKM compatibility with stock LH7n V782 remains unproven**. A complete stock V782 export/CRC map (or exact stock build outputs) is still required for a conclusive static ABI assessment.


## 9. AOSP GKI 5.10.209 KMI-list cross-check (2026-12-16)

A public cross-device reference repository, `xerootg/linux-duoqin-f25pro`, reports the same full kernel release string as the LH7n inventory:
`5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`.
That repository concerns a different device and SoC (DuoQin / MT8786), so it is only a cross-device clue, not direct proof of the LH7n build provenance. It pins its AOSP common-kernel submodule to tag `android12-5.10.209_r00`, commit `f5f23fd864fcc7ed2ba6176e044902afa7131e6b`.

The exact AOSP tag's `build.config.gki.aarch64` includes the generic AArch64 ABI list plus the MTK and Transsion KMI symbol lists, and sets `TRIM_NONLISTED_KMI=1` and `KMI_ENFORCED=1`. Its `android/abi_gki_aarch64_mtk` list contains 2,802 symbols; `android/abi_gki_aarch64_transsion` contains 84. The base generic `abi_gki_aarch64` list contains only `module_layout` and `__put_task_struct`.

Static name-only intersection for the 243 undefined imports in the downloaded KSUN CI artifact:
- 124 / 243 names occur in the AOSP tag's MTK KMI list.
- 1 / 243 occurs in the base generic AArch64 list (`__put_task_struct`).
- 0 / 243 occur in the Transsion-specific list.
- 112 names occur in both the AOSP MTK list and the LH7n vendor-module CRC observation dataset.
- 12 occur in the MTK KMI list but not in the vendor-module observation sample.
- 2 occur in the vendor-module observation sample but not in the MTK KMI list.

Interpretation:
- This makes the AOSP `android12-5.10.209_r00` tree a useful reference for the likely GKI-era ABI family, and the 112-name three-way overlap is stronger evidence of shared symbol naming than either earlier comparison alone.
- It still does **not** prove that the installed LH7n V782 kernel was built from this exact tag, that all listed symbols are exported in its final binary, or that its vendor config and local patches preserve identical CRCs.
- KMI lists are not a complete `Module.symvers`; names outside the lists are not automatically unavailable, and names inside them are not proof of identical device-specific CRCs.
- The other device's kernel config has the same values for the key options checked here (`KPROBES`, `MODULES`, `MODVERSIONS`, `TRIM_UNUSED_KSYMS`, `IKHEADERS`, Clang CFI/LTO, and `MODULES_USE_ELF_RELA`), but it is not the LH7n config and is not substituted for it.

Conclusion remains unchanged: this narrows the likely source/ABI family but does not establish KSUN LKM compatibility with stock LH7n V782. Exact stock build outputs or a verified stock export/CRC map are still missing.
