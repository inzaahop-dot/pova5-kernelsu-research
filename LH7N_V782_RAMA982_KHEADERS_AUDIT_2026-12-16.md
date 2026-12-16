# LH7n V782 — новый аудит артефактов и Rama982 5.10.209 (2026-12-16)

Статус: статический анализ предоставленных Dropbox-артефактов и публичных описаний. Совместимость LKM с заводским ядром не подтверждена. Никакой прошивки/загрузки модулей не выполнялось.

## 1. Новые файлы в Dropbox

В каталоге `/lh7n` обнаружены:
- `v782report.txt` — 46,677 байт;
- `stock_kernel_config.txt` — 181,481 байт;
- `config-5.10.209.gz` — 39,516 байт;
- `kheaders-5.10.209.tar.xz` — 3,606,600 байт;
- `rama982-gki-kernel-v1.11-5.10.209.zip` — 22,669,989 байт;
- `rama982_deep_report.txt` — 8,205 байт;
- прежние Mahiru symbol/CRC/ELF отчёты.

## 2. Подтверждённые параметры stock V782

Из `v782report.txt` и `stock_kernel_config.txt`:
- kernel release: `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`;
- `CONFIG_KPROBES=y`;
- `CONFIG_MODULES=y`;
- `CONFIG_MODVERSIONS=y`;
- `CONFIG_MODULES_USE_ELF_RELA=y`;
- `CONFIG_KALLSYMS=y`, `CONFIG_KALLSYMS_ALL=y`;
- `CONFIG_LTO_CLANG_FULL=y`;
- `CONFIG_CFI_CLANG=y`, `CONFIG_CFI_CLANG_SHADOW=y`;
- `CONFIG_MODULE_SIG` выключен.

Это подтверждает базовые prerequisites KSU и поддержку внешних модулей на уровне конфигурации. Однако LTO/CFI и MODVERSIONS делают совпадение сборочной среды и ABI важным; одних флагов Kconfig недостаточно.

В `v782report.txt` адреса в таблицах модулей/символов показаны нулевыми. Это не даёт пригодной полной карты адресов экспортов ядра. Список импортов vendor .ko и CRC, собранный ранее, не является списком экспортов vmlinux.

## 3. Новый кандидат: Rama982 GKI 5.10.209

В Dropbox лежит архив `rama982-gki-kernel-v1.11-5.10.209.zip`. По предоставленному отчёту его Image содержит:
- `Linux version 5.10.209-rama982-gki-v1.11-ksu-gef65a86e71bd`;
- строковые маркеры KernelSU и KSU kprobe hooks;
- AnyKernel installer с `block=boot`, `flash_boot`, `do.modules=0`, `do.systemless=1`, `devicecheck=0`.

Публичная страница SourceForge подтверждает существование архива Rama982 GKI v1.11 для Linux 5.10.209. Публичный канал POVA 5 перечисляет POVA 5 (LH7n) среди устройств, для которых выпускались kernels Rama982/Transsion MT6789 с KernelSU. Эти сведения показывают, что у MT6789/LH7n существовала custom-kernel ветка 5.10.209 с интегрированным KernelSU.

Ограничения:
- это custom boot-kernel package, а не отдельный `kernelsu.ko` для заводского V782;
- строковые маркеры не доказывают, что там именно KernelSU Next (мог быть классический KernelSU);
- `devicecheck=0` в установочном скрипте не является доказательством совместимости с конкретной прошивкой;
- совпадение базовой версии 5.10.209 не означает совпадения конфигурации, patchset, vendor ABI или boot layout;
- архив нельзя считать безопасной заменой штатного ядра.

## 4. Что дают kheaders и config

Наличие `kheaders-5.10.209.tar.xz` — полезный дополнительный артефакт: он может содержать заголовки и сгенерированные include-файлы именно работающего ядра. Но kheaders обычно не содержит полного `vmlinux` и не заменяет `Module.symvers`. Пока архив не распакован и его содержимое не проверено, наличие там `Module.symvers` не утверждается.

Даже если kheaders достаточно для компиляции части внешнего модуля, для полноценной MODVERSIONS/ABI-проверки всё равно нужен точный stock symbol/CRC dataset и проверка разрешённых экспортов.

## 5. Следующие технические блокеры

1. Получить из stock V782 полный экспортный набор ядра (или точный `vmlinux`/эквивалент).
2. Получить точный `Module.symvers` либо достоверные CRC всех требуемых KSUN imports.
3. Извлечь таблицу undefined imports из самого официального KSUN v3.4.2 .ko.
4. Сопоставить каждый import с реально экспортируемым символом stock V782, включая namespace/GPL ограничения и CRC.
5. Только после статической проверки можно обсуждать контролируемый runtime test; сейчас его не проводили.

## 6. Итог

| Вопрос | Статус |
|---|---|
| KSU prerequisites в stock config | Подтверждены |
| Stock module support и MODVERSIONS | Подтверждены |
| LTO/CFI особенности stock | Подтверждены |
| Существование custom Rama982 5.10.209 kernel с KSU для MT6789/LH7n | Подтверждено публичными описаниями и локальным отчётом |
| Rama982 archive = stock V782 | Нет |
| Rama982 archive = standalone KSUN LKM | Нет |
| Official KSUN LKM совместим с stock V782 | Не подтверждено |
| Полный stock export/CRC comparison | Не выполнен |

Главный вывод: новый архив Rama982 доказывает существование альтернативного custom kernel для семейства MT6789/LH7n на той же базовой версии 5.10.209, но не решает задачу KernelSU Next LKM на неизменённом заводском ядре. Самый перспективный новый артефакт для дальнейшей статической работы — точные stock kheaders и config; решающим всё ещё остаётся полный stock export/CRC набор.
