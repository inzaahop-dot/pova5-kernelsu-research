# Changelog

## 2026-12-15 — Initial research baseline

- Создана документация проекта TECNO POVA 5 / LH7n.
- Зафиксированы сведения об устройстве, прошивке и kernel release.
- Добавлены известные фрагменты kernel config: KPROBES, MODULES, MODVERSIONS, OVERLAY_FS.
- Добавлена ссылка на официальный KernelSU Next.
- OnePlus Pad Go KSUN ZIP зафиксирован как исследовательский пример.
- Явно отмечено, что OnePlus ZIP не предназначен для прошивки на TECNO.
- Готовый образ или ZIP для TECNO LH7n пока не подтверждён.

## Правило ведения журнала

Каждый новый вывод должен иметь источник и статус:

- **Confirmed** — проверено на самом LH7n или подтверждено первичным источником.
- **Observed** — получено из диагностического вывода, но требует независимой проверки.
- **Candidate** — найдено как возможное направление исследования.
- **Rejected** — не подходит или недостаточно данных для безопасного применения.


## 2026-12-15 — Source audit update

- Found MillenniumOSS device tree for TECNO POVA 5 (LH7n).
- Confirmed BoardConfig uses boot header v4, generic kernel image, LZ4 ramdisk, DTB/DTBO and MT6789 platform settings.
- Found Chihiro prebuilt kernel reference for LH7n; its source branch Makefile reports Linux 5.10.257, unlike the user's stock 5.10.209.
- Found community reports that Mahiru Rose 5.0.2 KSUN includes KernelSU Next 1.1.1 and SUSFS 1.5.11 and lists LH7n among tested devices.
- Added explicit warning that model-level testing does not prove compatibility with firmware build 250416V782.
- No device partitions were modified; no ZIP was installed.


## 2026-12-15 — Mahiru release cross-check

- Confirmed the official Mahiru v6.0 Snowdrop KSUN asset and its published SHA-256.
- Release notes identify Linux 5.10.246, KernelSU Next 1.1.1, SusFS 1.5.2+ R23, and Clang 19.0.1.
- Community sources list LH7n among tested devices.
- Marked it as a stronger research candidate, not a confirmed match for stock HiOS V782.
- Noted that later Mahiru releases changed root variants; filenames alone are insufficient.
- Binary archive and installer script remain uninspected; no device writes performed.
