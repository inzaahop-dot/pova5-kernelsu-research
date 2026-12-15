# Downloads and source links

Ссылки ниже разделены на официальные исходники и сторонние сборки для других устройств. Наличие ссылки не означает совместимость с TECNO POVA 5.

## 1. Официальный KernelSU Next

- Репозиторий: https://github.com/KernelSU-Next/KernelSU-Next
- Документация KernelSU: https://kernelsu.org/
- Это исходный код и документация, не готовый образ для LH7n.

## 2. OnePlus Pad Go — reference ZIP

- Release: https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/releases/tag/v2.4.0-r1
- Файл: [AK3_OP-PAD-GO_A14_android12-5.10.209_KSUN_33497_SuSFS_v2.4.0.zip](https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/releases/download/v2.4.0-r1/AK3_OP-PAD-GO_A14_android12-5.10.209_KSUN_33497_SuSFS_v2.4.0.zip)
- Размер: 20,794,317 bytes
- SHA-256: `eb54492749b2a1220b81509dbd1cf5efce7589d8ab62555ff610f37046b42227`
- Статус: только для анализа. Пакет предназначен для OnePlus Pad Go, НЕ для TECNO LH7n.

## 3. Дополнительный проект

- WildKernels OnePlus KernelSU/SUSFS: https://github.com/WildKernels/OnePlus_KernelSU_SUSFS
- Releases: https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/releases
- Примеры сборок для конкретных моделей OnePlus; не универсальные пакеты.

## 4. Что не загружено

- Не загружен сторонний ZIP.
- Не загружены boot/vendor_boot образы.
- Не загружены непроверенные исходники.
- Не заявлена готовая KSUN-сборка для POVA 5.

SHA-256 подтверждает целостность файла относительно опубликованного хеша, но не безопасность и не совместимость.


## 5. Mahiru Rose 5.0.2 KSUN — community-reported LH7n candidate

Community posts identify the Mahiru GKI Kernel v5.0.2 Rose Main/KSUN variant as containing KernelSU Next 1.1.1 and SUSFS 1.5.11, with LH7n explicitly listed among tested devices. This is the most relevant candidate found so far for the POVA 5 model.

- Community post: https://t.me/s/pova5series?q=%23Kernel
- Archive discussion: https://4pda.to/forum/index.php?showtopic=1081529&st=5500
- Exact file name previously reported by the user: `Mahiru-v5.0.2-Rose-KSUN.zip`
- Reported size in the forum index: approximately 18.99 MB.
- Status: **not yet verified against the user's local archive or firmware build 250416V782**.

No direct release asset URL or verified SHA-256 for this exact Rose ZIP has been established here. Do not substitute the unrelated Mahiru Snowdrop KWS/VNL releases. Before considering any installation, inspect the exact local ZIP, its installer script, kernel release, target partitions, and checksum.

## 6. MillenniumOSS source trees

- LH7n device tree: https://github.com/MillenniumOSS/android_device_tecno_LH7n
- LH7n prebuilt device kernel files: https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel
- Common prebuilt kernel tree: https://github.com/MillenniumOSS/android_device_millennium_common-kernel
- Common kernel source: https://github.com/MillenniumOSS/android_kernel_common_android12-5.10
- Detailed audit: [SOURCE_AUDIT.md](SOURCE_AUDIT.md)

Note: Chihiro is identified as a 5.10.257 kernel for LH7n-family custom ROM builds; the user's stock kernel is 5.10.209. These are not interchangeable.


## 5. Mahiru v6.0 Snowdrop — KSUN reference

- Official release: https://github.com/MillenniumOSS/mahiru_releases/releases/tag/v6.0-Snowdrop
- Asset: [Mahiru-v6.0-Snowdrop-KSUN.zip](https://github.com/MillenniumOSS/mahiru_releases/releases/download/v6.0-Snowdrop/Mahiru-v6.0-Snowdrop-KSUN.zip)
- Size: 19,929,643 bytes
- SHA-256: `5c135dbbae3281b9ad15b94bd6f8c6eab6e5a88ceb8f5e3eb38590b7eafe1468`
- Release notes: Android 12 / 5.10 GKI base, merged Linux 5.10.246, KernelSU Next 1.1.1, SusFS 1.5.2+ R23, AOSP Clang 19.0.1.
- Community compatibility reports list LH7n among tested devices, but this is not confirmation for every stock firmware build.

**Status:** stronger LH7n candidate for source/archive analysis, but not verified on the user's HiOS build `LH7n-H894LM-U-RU-250416V782`. Do not flash before inspecting the exact archive and matching its kernel/boot requirements.

## 6. Mahiru release variant warning

- Mahiru v6.0-Snowdrop explicitly has a `KSUN` ZIP.
- Later v6.0.1 notes describe a switch from KernelSU Next to KowSU.
- Later release naming and notes are not fully consistent across variants; do not assume a `Main`, `KWS`, or `VNL` filename means KSUN. Verify the release description and actual archive contents.
