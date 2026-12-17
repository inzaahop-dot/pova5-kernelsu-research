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

## Самая перспективная новая зацепка

Найден [Enginex0/Super-Builders](https://github.com/Enginex0/Super-Builders): его workflow собирает KernelSU Next для Android 12 / Linux 5.10.209. В его `device-profiles.json` профиль Xiaomi Redmi 14C содержит тот же stock kernel release suffix, timestamp и Clang 12.0.5, что и зафиксированные на LH7n. Это указывает на общий GKI build lineage и даёт полезную базу для дальнейшего сравнения.

**Это не означает, что образ Redmi 14C подходит TECNO.** Workflow собирает generic GKI и не доказывает совместимость с MT6789 vendor modules, DTB/DTBO и boot/vendor_boot текущей HiOS V782. Подробности и ограничения — в [отдельном аудите](GKI_5.10.209_KSUN_REFERENCE.md).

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
