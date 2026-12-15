# GKI 5.10.209 + KernelSU Next — внешний build reference

Дата проверки: 2026-12-15

## Почему этот репозиторий важен

Найден проект [Enginex0/Super-Builders](https://github.com/Enginex0/Super-Builders), в котором есть отдельный workflow сборки KernelSU Next для Android 12 / Linux 5.10.209.

Это более подходящая исследовательская база, чем Mahiru 5.10.246 или Chihiro 5.10.257, потому что совпадает базовая версия ядра с текущим stock kernel TECNO LH7n.

Ссылки:
- [Каталог android12-5.10](https://github.com/Enginex0/Super-Builders/tree/main/android12-5.10)
- [README каталога](https://github.com/Enginex0/Super-Builders/blob/main/android12-5.10/README.md)
- [defconfig.fragment](https://github.com/Enginex0/Super-Builders/blob/main/android12-5.10/defconfig.fragment)
- [Workflow KernelSU Next](https://github.com/Enginex0/Super-Builders/blob/main/.github/workflows/build-ksu-next.yml)
- [Device profiles](https://github.com/Enginex0/Super-Builders/blob/main/device-profiles.json)

## Самая важная находка: совпадает stock build identity

В `device-profiles.json` есть профиль `lake` (Xiaomi Redmi 14C), у которого указаны:

- Android: `android12`
- Kernel: `5.10`
- Sublevel: `209`
- OS patch level: `2024-05`
- Stock release suffix: `-android12-9-00016-g7c6bbcca33e1-ab12029497`
- Version string: `#1 SMP PREEMPT Fri Jun 28 13:58:53 UTC 2024`
- Compiler: Android clang `12.0.5`

Эти значения совпадают с зафиксированной на TECNO LH7n частью kernel identity:

`5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`

Это сильная зацепка, что stock LH7n и профиль lake используют один и тот же общий GKI build lineage / kernel identity. Но это **не доказывает одинаковую конфигурацию, vendor KMI, DTB, DTBO или совместимость образа**. Профиль lake используется workflow для подстановки строк идентичности сборки; он не добавляет поддержку платы TECNO.

## Что можно взять из конфигурации KSUN

В `android12-5.10/defconfig.fragment` указаны:

- `CONFIG_KSU=y` — встроенная интеграция KernelSU-Next.
- `CONFIG_KALLSYMS=y` и `CONFIG_KALLSYMS_ALL=y`.
- SUSFS-параметры, зависящие от применённых патчей.
- `CONFIG_TMPFS_XATTR=y` и `CONFIG_TMPFS_POSIX_ACL=y` для overlayfs/KSU module overlays.
- Дополнительные параметры ZRAM и KPM — отдельные функции, не обязательные для минимальной проверки KSUN.

В README описан порядок патчей: SUSFS foundation → enhancements → KSU-specific fixes → ZeroMount. Это набор конкретного проекта, а не универсальная инструкция для любого дерева 5.10.

## Что делает workflow

Workflow:
1. Инициализирует Google Android kernel manifest по ветке вида `common-android12-5.10-2024-05`.
2. Подключает KernelSU-Next через upstream setup script и фиксируемый commit.
3. Применяет патчи SUSFS/ZeroMount и дополнительные compatibility scripts.
4. Собирает общий ARM64 GKI kernel и упаковывает его в AnyKernel3 artifact.
5. Может подставить stock release identity из device profile.

Важное ограничение: workflow ориентирован на общий GKI kernel. Он не собирает автоматически LH7n-specific DTB/DTBO и не доказывает совместимость с MediaTek vendor modules из HiOS V782.

Кроме того, в workflow есть шаги обхода ABI/module checks. Поэтому успешная сборка или готовый artifact не означают, что vendor modules TECNO будут корректно загружаться. Для нашего исследования эти обходы нельзя считать доказательством совместимости.

## Что пока НЕ подтверждено

- Что Google manifest target `common-android12-5.10-2024-05` совпадает с точным исходным commit stock TECNO.
- Что конфигурация из Super-Builders воспроизводит stock LH7n config.
- Что CRC экспортируемых символов совпадают с требованиями модулей TECNO.
- Что готовый AnyKernel3 artifact содержит подходящие LH7n DTB/DTBO и boot/vendor_boot layout.
- Что его можно использовать на stock HiOS V782.

## Следующий исследовательский шаг

Использовать Super-Builders только как **reference для способа подключения KSUN к GKI 5.10.209**. Далее сравнить:
1. исходный manifest/common commit и kernel config с доступными данными stock LH7n;
2. `Module.symvers` кандидата с CRC из stock vendor modules;
3. отдельные LH7n DTB/DTBO и vendor module assets;
4. упаковку boot/vendor_boot с реальными stock image headers.

До прохождения этих проверок никакой собранный generic GKI image или AnyKernel3 ZIP не считать готовым для установки на TECNO.

Статус: **сильная исследовательская зацепка; не готовая прошивка**.
