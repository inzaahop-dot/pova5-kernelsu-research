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
