# Source audit — MillenniumOSS / Mahiru

Дата проверки: 2026-12-15

## 1. Репозитории устройства

| Репозиторий | Назначение |
|---|---|
| https://github.com/MillenniumOSS/android_device_tecno_LH7n | Device tree для TECNO POVA 5 |
| https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel | DTB, DTBO и prebuilt kernel modules |
| https://github.com/MillenniumOSS/android_device_millennium_common-kernel | Общие prebuilt kernel images |
| https://github.com/MillenniumOSS/android_kernel_common_android12-5.10 | Общий исходный код ядра |

## 2. Что подтверждено в device tree

В `BoardConfig.mk` ветки `lineage-24.0` обнаружены параметры:

```make
BOARD_BOOT_HEADER_VERSION := 4
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_RAMDISK_USE_LZ4 := true
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
TARGET_BOARD_PLATFORM := mt6789
LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz
```

Также указано использование предварительно собранных DTBO/DTB и модулей из отдельного device-specific kernel repository.

## 3. Chihiro kernel

README репозитория common prebuilt kernel tree указывает:

- Chihiro строится из исходников `android_kernel_common_android12-5.10`, ветка `chihiro-rebase`.
- Chihiro предназначен в том числе для LH7n.
- Makefile ветки `chihiro-rebase` указывает Linux 5.10.257.

Это не та же версия, что стоковое ядро текущего устройства: `5.10.209-android12-9`.

Ветка device-specific kernel files содержит DTB/DTBO и модули, но не является самостоятельным исходным кодом ядра. Это дерево полезно для изучения структуры сборки кастомной ROM, но его нельзя считать заменой стоковому boot image.

## 4. Mahiru Rose 5.0.2 KSUN

Публичные сообщения сообщества по POVA 5 указывают:

- Версия: Mahiru GKI Kernel 5.0.2 Rose.
- KSUN/Main variant: KernelSU Next 1.1.1.
- SUSFS: 1.5.11.
- Авторы: sekai_de_ichiban_de_ouji_sama и Miyako226.
- В списке тестов прямо указан LH7n.
- Указано требование Clang 19 для сборки.

Ссылки на сообщения:
- https://t.me/s/pova5series?q=%23Kernel
- https://t.me/s/gkikernel/173
- https://4pda.to/forum/index.php?showtopic=1081529&st=5500

Пользователь ранее сообщал, что скачал файл `Mahiru-v5.0.2-Rose-KSUN.zip`. Фактическое содержимое этого экземпляра здесь не проверено. Перед любым дальнейшим решением требуется отдельно проверить архив и его install script.

## 5. Практический вывод

- Mahiru Rose 5.0.2 KSUN — самый релевантный найденный кандидат по заявленной совместимости с моделью LH7n.
- Это не подтверждает совместимость с конкретной сборкой HiOS `250416V782`.
- Chihiro 5.10.257 — полезная исходная база для изучения, но отличается от стокового 5.10.209.
- Никакие файлы не прошивались и не загружались в устройство в ходе этой проверки.
- До анализа содержимого ZIP статус остаётся **не проверен для текущей прошивки**.


## 6. Дополнительная проверка исходников (2026-12-15)

Проверены первичные файлы GitHub API:

- Device tree: https://github.com/MillenniumOSS/android_device_tecno_LH7n/tree/lineage-24.0
- BoardConfig: https://github.com/MillenniumOSS/android_device_tecno_LH7n/blob/lineage-24.0/BoardConfig.mk
- Common kernel sources: https://github.com/MillenniumOSS/android_kernel_common_android12-5.10/tree/chihiro-rebase
- Common prebuilt images: https://github.com/MillenniumOSS/android_device_millennium_common-kernel/tree/seventeen
- Device-specific kernel assets: https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel/tree/sixteen-mck

### Что показал BoardConfig

В ветке `lineage-24.0` указано:

- `BOARD_BOOT_HEADER_VERSION := 4`
- `BOARD_USES_GENERIC_KERNEL_IMAGE := true`
- `BOARD_RAMDISK_USE_LZ4 := true`
- `BOARD_KERNEL_SEPARATED_DTBO := true`
- `BOARD_INCLUDE_DTB_IN_BOOTIMG := true`
- `TARGET_BOARD_PLATFORM := mt6789`
- `LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz`
- `TARGET_KERNEL_SOURCE := $(COMMON_GKI_PATH)/kernel-headers`

Это подтверждает, что дерево сборки POVA 5 использует общий prebuilt Chihiro GKI kernel image, а не локально собирает ядро из каталога `kernel/tecno/TECNO-LH7n`.

### Версия Chihiro

Файл Makefile ветки `chihiro-rebase` указывает:

```make
VERSION = 5
PATCHLEVEL = 10
SUBLEVEL = 257
```

В `arch/arm64/configs/gki_defconfig` указано:

```text
CONFIG_LOCALVERSION="-KagamiChihiro-MillenniumTeam"
CONFIG_KPROBES=y
CONFIG_MODULES=y
CONFIG_MODULE_UNLOAD=y
CONFIG_MODVERSIONS=y
CONFIG_CFI_CLANG=y
CONFIG_LTO_CLANG_FULL=y
```

Таким образом, Chihiro — kernel 5.10.257, тогда как на текущей стоковой прошивке LH7n наблюдается 5.10.209. Chihiro не является drop-in заменой стоковому ядру.

### Device-specific kernel assets

Репозиторий `android_device_tecno_LH7n-kernel` содержит DTB, DTBO, ramdisk и vendor_dlkm assets. Это полезные данные для сборки кастомной ROM, но это не полноценное исходное дерево ядра.

### Итог

- Найдено реальное ядро, заявленное разработчиками как предназначенное в том числе для LH7n: Chihiro.
- Его исходники доступны, но версия 5.10.257 отличается от стокового 5.10.209.
- Наличие KPROBES/MODULES/MODVERSIONS в Chihiro делает его интересным для дальнейшей KSUN-интеграции, но не подтверждает совместимость с текущей HiOS.
- Для дальнейшей работы нужно либо найти точные исходники/базу 5.10.209 от TECNO, либо отдельно рассматривать Chihiro как кастомное ядро для совместимой кастомной ROM. Эти два направления нельзя смешивать.


## 7. Mahiru official release archive — variant verification

Official release repository:
https://github.com/MillenniumOSS/mahiru_releases

The v6.0 Snowdrop release page confirms a separate KSUN asset:

- `Mahiru-v6.0-Snowdrop-KSUN.zip`
- Size: 19,929,643 bytes
- SHA-256: `5c135dbbae3281b9ad15b94bd6f8c6eab6e5a88ceb8f5e3eb38590b7eafe1468`
- Kernel base stated in release notes: Android 12 / 5.10 GKI, merged Linux 5.10.246.
- KSUN manager: 1.1.1.
- SusFS module version noted: 1.5.2+ R23.
- Compiler: AOSP Clang 19.0.1.

The v6.0.1 release changelog says it switches from KernelSU Next to KowSU. Therefore, later Mahiru filenames must not be assumed to contain KSUN based on the project name alone. Check each release's exact variant notes.

The 4PDA POVA 5 kernel thread and the POVA 5 Telegram updates list LH7n among devices tested with Mahiru. This is model-level community evidence only; it does not prove the archive is safe for the exact HiOS build V782.

The binary ZIP could not be inspected in this session. Its install script, target partition, and embedded kernel image remain unverified. No flash recommendation is made.
