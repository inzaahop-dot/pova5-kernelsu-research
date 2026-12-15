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
- [SOURCE_AUDIT.md](SOURCE_AUDIT.md) — проверка исходников MillenniumOSS и Mahiru.
- [CHANGELOG.md](CHANGELOG.md) — журнал исследования.

## Текущий вывод

Совпадение версии Linux (5.10.209), архитектуры ARM64 или SoC MT6789 **не доказывает совместимость** готового ZIP. Нужны совпадение kernel/KMI ABI, конфигурации, symbol table, ramdisk/boot layout, DTB и vendor-части. Сборка OnePlus Pad Go здесь — только исследовательский образец.

## Безопасность

1. Сохраняйте оригинальные `boot_a`, `vendor_boot_a` и другие нужные разделы.
2. Не заменяйте текущий boot и не устанавливайте неизвестные ZIP ради проверки.
3. Перед экспериментом проверяйте целевое устройство, kernel release, формат образов и способ восстановления.
4. Не публикуйте токены, серийные номера и персональные данные.

## Источники

- [KernelSU Next — исходный код](https://github.com/KernelSU-Next/KernelSU-Next)
- [KernelSU — документация](https://kernelsu.org/)
- [WildKernels — OnePlus KSUN/SUSFS releases](https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/releases)
