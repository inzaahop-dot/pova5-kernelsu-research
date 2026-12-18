# TECNO POVA 5 (LH7n) — KernelSU Next research

Исследовательский проект по проверке возможности запуска **KernelSU Next (KSUN)** на TECNO POVA 5, модель LH7n.

> **Статус: исследование, не готовая прошивка.** В репозитории пока нет ядра, boot.img, vendor_boot.img или ZIP, подтверждённого для TECNO LH7n. Не прошивайте сторонние сборки из раздела Downloads.

## Устройство

- Модель / device: `TECNO LH7n` / `TECNO-LH7n`
- SoC: MediaTek MT6789
- ABI: arm64-v8a
- Android: 14 (API 34), HiOS 14
- Build: `LH7n-H894LM-U-RU-250416V782`
- Kernel: `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`

## Документы

- [DEVICE.md](DEVICE.md) — характеристики и диагностика.
- [COMPATIBILITY.md](COMPATIBILITY.md) — оценка совместимости.
- [DOWNLOADS.md](DOWNLOADS.md) — исходники и reference downloads.
- [SOURCE_AUDIT.md](SOURCE_AUDIT.md) — проверка исходников MillenniumOSS, Mahiru и других кандидатов.
- [CHIHIRO_KSUN_AUDIT.md](CHIHIRO_KSUN_AUDIT.md) — отдельный аудит Chihiro, ABI и встроенной интеграции KernelSU Next.
- [GKI_5.10.209_KSUN_REFERENCE.md](GKI_5.10.209_KSUN_REFERENCE.md) — найденный build reference Android GKI 5.10.209 с KernelSU Next.
- [KSUN_INTEGRATION_R1.md](KSUN_INTEGRATION_R1.md) — pinned source-integration scaffold, ограничения и проверки.
- [DROPBOX_LH7N_EVIDENCE_RECONCILIATION.md](DROPBOX_LH7N_EVIDENCE_RECONCILIATION.md) — разбор существующих файлов из Dropbox `/lh7n`.
- [CHANGELOG.md](CHANGELOG.md) — журнал исследования.

## Два направления исследования

### 1. Chihiro — наиболее сильная LH7n custom-kernel зацепка

Device tree MillenniumOSS для LH7n выбирает `chihiro/Image.gz`. Дополнительная сверка дала точное совпадение списка `vendor_dlkm/modules.load`: **177/177 имён в том же порядке**, что и в стоковом V782 отчёте. Четыре проверенных vendor-модуля имеют стоковый vermagic 5.10.209, секцию `__versions` и совпадающий с ранее зафиксированным стоковым CRC `module_layout=0x7c24b32d`.

Это делает Chihiro наиболее предметной основой для отдельного исследования KSUN на LH7n. Но полного сравнения CRC всех импортируемых символов с точными экспортами Chihiro пока нет. Это не готовый образ для установки на HiOS V782.

Подробности: [CHIHIRO_KSUN_AUDIT.md](CHIHIRO_KSUN_AUDIT.md).

### 2. Stock V782 — отдельная ветка исследования

[Enginex0/Super-Builders](https://github.com/Enginex0/Super-Builders) содержит workflow сборки KSUN для Android 12 / Linux 5.10.209. В профиле lake есть тот же stock release suffix, timestamp и Clang 12.0.5, что и у LH7n. Это полезный reference для интеграции KSUN в общий GKI 5.10.209, но не полный исходный код TECNO и не доказательство ABI-совместимости.

Подробности: [GKI_5.10.209_KSUN_REFERENCE.md](GKI_5.10.209_KSUN_REFERENCE.md).

## Текущий вывод

Совпадение версии Linux (5.10.209), архитектуры ARM64, общего GKI build identity или SoC MT6789 **не доказывает совместимость** готового ZIP. Нужны совпадение kernel/KMI ABI, конфигурации, symbol CRC, ramdisk/boot layout, DTB/DTBO и vendor-части. Mahiru/Chihiro и generic GKI artifacts остаются исследовательскими образцами.

## Безопасность

1. Сохраняйте оригинальные `boot_a`, `vendor_boot_a` и другие нужные разделы.
2. Не заменяйте текущий boot и не устанавливайте неизвестные ZIP ради проверки.
3. Перед экспериментом проверяйте целевое устройство, kernel release, формат образов и способ восстановления.
4. Не публикуйте токены, серийные номера и персональные данные.

## Источники

- [KernelSU Next — исходный код](https://github.com/KernelSU-Next/KernelSU-Next)
- [KernelSU — документация](https://kernelsu.org/)
- [Enginex0/Super-Builders — Android 12 / 5.10 KSUN build reference](https://github.com/Enginex0/Super-Builders)
- [WildKernels — OnePlus KSUN/SUSFS releases](https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/releases)


## Current LH7n / Chihiro checkpoint (2026-12-18)

- Exact published Chihiro prebuilt source is pinned to Linux 5.10.275 commit [64f3fa590c50062bfba48099084a218be27ce7db](https://github.com/MillenniumOSS/android_kernel_common_millennium_android12-5.10/commit/64f3fa590c50062bfba48099084a218be27ce7db), not the older 5.10.257 lineage reference.
- Four representative LH7n vendor modules have a complete static import-CRC match: 572/572 imports resolved, zero CRC mismatches. See [the spot-check report](docs/LH7N_VENDOR_MODULE_CRC_SPOTCHECK.md).
- The full 177-module default load set and its provider dependency closure are not yet audited. Overall status remains **research-only / NO-GO for installation or flashing**.
- Read-only checks: [device preflight](scripts/device-compat-check.sh), [exact Chihiro source preflight](scripts/check-chihiro-source.sh), and [compatibility gate](docs/DEVICE_COMPATIBILITY_GATE.md).
