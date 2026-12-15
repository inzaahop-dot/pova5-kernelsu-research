# TECNO POVA 5 — device baseline

## Идентификация

| Поле | Значение |
|---|---|
| Модель | TECNO POVA 5 |
| Model | TECNO LH7n |
| Device | TECNO-LH7n |
| Board / SoC | mt6789 / MediaTek MT6789 |
| ABI | arm64-v8a |
| Android | 14 / API 34 |
| Прошивка | HiOS 14 |
| Build display | `LH7n-H894LM-U-RU-250416V782` |
| Fingerprint | `TECNO/LH7n-RU/TECNO-LH7n:14/UP1A.231005.007/250416V782:user/release-keys` |
| Kernel | `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497` |

## Сохранённые сведения об образах

По результатам предыдущего анализа:

- `boot_a.img`: boot image header v4; kernel около 19.6 MB; ramdisk около 1.1 MB.
- `vendor_boot_a.img`: header v4; vendor ramdisk около 29 MB; DTB около 198 KB.
- Для vendor_boot извлечён DTB, размер около 193 KiB.
- Командная строка vendor_boot: `bootopt=64S3,32N2,64N2`.

Размеры округлены; перед дальнейшей работой перепроверить по оригинальным файлам и контрольным суммам.

## Фрагменты kernel config

```text
CONFIG_KPROBES=y
CONFIG_MODULES=y
CONFIG_MODVERSIONS=y
# CONFIG_MODULE_SIG is not set
CONFIG_OVERLAY_FS=y
CONFIG_OVERLAY_FS_REDIRECT_ALWAYS_FOLLOW=y
```

Также встречаются параметры `CONFIG_GKI_HIDDEN_*`.

Диагностические наблюдения:

- `/proc/sys/kernel/kptr_restrict = 2`
- `/proc/sys/kernel/modules_disabled = 0`
- В `/proc/kallsyms` видны имена некоторых функций, но адреса скрыты и равны нулю.
- В `/vendor/lib/modules` присутствуют vendor-модули MediaTek, включая компоненты GPU/Mali, камеры и аудио.

## Что ещё нужно получить

- Полный актуальный `.config` текущего ядра.
- `uname -a`, `uname -r` и точный kernel build ID.
- Сведения о KMI/GKI и экспортируемых символах.
- Список vendor modules с версиями и зависимостями.
- Проверенные SHA-256 исходных `boot_a.img` и `vendor_boot_a.img`.
- Сопоставление DTB/DTBO и разделов текущей прошивки.

Наличие `CONFIG_KPROBES=y` и `CONFIG_MODULES=y` само по себе не подтверждает, что конкретный KSUN LKM загрузится.
