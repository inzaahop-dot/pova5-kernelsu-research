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


## 8. Rama982 — POVA 5 compatibility history and 5.10.209 clarification (2026-12-15)

### Direct LH7n evidence

The 4PDA Infinix Note 30 kernel thread lists Rama982's **Custom Kernel + GPU OC v1.3b** as supporting:
- Infinix Note 30 (X6833B)
- Infinix Note 30 Pro (X678B)
- POVA 4 Pro (LG8n)
- **POVA 5 (LH7n)**

The same post identifies it as a Transsion MT6789 kernel based on Linux 5.10.201. This is direct model/platform evidence for an earlier Rama982 build, not evidence that every later GKI release is compatible.

Source:
https://4pda.to/forum/index.php?showtopic=1073974&st=380

The POVA 5 kernel thread later lists Rama982 GKI v1.9 (Linux 5.10.208) with LH7n in its supported-device list:
https://4pda.to/forum/index.php?showtopic=1073974&st=880

The POVA 5 community Telegram archive also lists Rama982 GKI v1.14 (Linux 5.10.214) under the POVA 5 channel and tags it #LH7n:
https://t.me/s/pova5series?q=%23Kernel

### What is and is not established about v1.11 / 5.10.209

SourceForge lists the file `rama982-gki-kernel-v1.11-5.10.209.zip` (22.7 MB) and publishes SHA-256:
`1d53368140308775fbb6c12c1dd889943728e8eaf9e72166ba6c631f945937cc`

File listing:
https://sourceforge.net/projects/rama982/files/KERNEL/

A 4PDA post dated 2024-03-04 describes v1.11 as Linux 5.10.209, upstreamed against AOSP android12-5.10 and android12-5.10-lts, with KernelSU v0.8.1:
https://4pda.to/forum/index.php?showtopic=1073974&st=1560

**Important distinction:** that v1.11 post is in the Infinix Note 30 discussion and does not itself establish LH7n support. The earlier 5.10.201 MT6789 build and later 5.10.208/5.10.214 GKI reports establish a history of Rama982 kernels being used/listed for LH7n, but do not prove that the exact v1.11 ZIP matches this phone's stock firmware V782.

### Rama982 source repository check

Repository:
https://github.com/ramabondanp/android_kernel_common-5.10

Its default branch is an Android Common Kernel `android12-5.10` tree. A repository search did not locate an exact `5.10.209` source tag or an MT6789 device-specific driver tree in the indexed files. This is an Android common kernel source, not a complete TECNO MTK vendor kernel tree.

### Current assessment

| Candidate | Evidence | Assessment |
|---|---|---|
| Rama982 GpuOC v1.3b, 5.10.201 | Explicitly lists LH7n and MT6789 | Historical direct-device candidate |
| Rama982 GKI v1.9, 5.10.208 | Explicitly lists LH7n | Historical direct-device GKI candidate |
| Rama982 GKI v1.11, 5.10.209 | Exact kernel version, but LH7n not established in its own release post | Version match only |
| Rama982 GKI v1.14, 5.10.214 | Listed in POVA 5 channel with LH7n tag | Model-relevant later GKI candidate |
| Rama982 RE KSUN releases, 5.10.235+ | Newer common GKI builds; no exact V782 validation found | Research only |

No archive from these releases has been installed or recommended for installation. No compatibility claim is made for stock firmware `LH7n-H894LM-U-RU-250416V782`.


## 9. Current Millennium common-kernel branches (2026-12-15)

The active MillenniumOSS common-kernel repository is:
https://github.com/MillenniumOSS/android_kernel_common_millennium_android12-5.10

Its branch list includes:
`android12-5.10`, `android12-5.10-lts`, `chihiro-main`, `millennium-dev`, `mahiru-eol`, and related device/project branches.

The first lines of each branch Makefile were fetched directly:

| Branch | Makefile SUBLEVEL | Reported base |
|---|---:|---|
| android12-5.10 | 260 | 5.10.260 |
| android12-5.10-lts | 264 | 5.10.264 |
| chihiro-main | 275 | 5.10.275 |
| millennium-dev | 275 | 5.10.275 |
| mahiru-eol | 265 | 5.10.265 |

None of these current branches is the exact stock 5.10.209 source snapshot. They are useful for modern GKI/KSUN research and LH7n custom-ROM context, but they are not a source match for stock V782.

The repository README describes Android Common Kernel contribution rules; it does not identify a complete TECNO MT6789 vendor kernel tree. The separate Millennium device repositories supply device tree, vendor files, DTB/DTBO and prebuilt modules.

### Updated source-search conclusion

No public source tree matching the exact stock release string
`5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`
has been verified so far.

The strongest verified public leads remain:
1. Rama982 historical LH7n/MT6789 builds (device compatibility history, not stock source).
2. MillenniumOSS common kernel + LH7n device tree and vendor assets (newer custom-ROM build system, not stock 5.10.209).
3. User's own stock boot/vendor_boot images and kernel config as reference artifacts for read-only comparison.

Do not infer that a newer common kernel can be substituted into the current HiOS installation.


## 10. Millennium common kernel: direct KSUN / MT6789 config check (2026-12-15)

Inspected the following files from branch `android12-5.10` in
`MillenniumOSS/android_kernel_common_millennium_android12-5.10`:

- `Makefile` — reports Linux 5.10.260.
- `README.md` — describes Android Common Kernel contribution rules.
- `arch/arm64/configs/gki_defconfig` — generic Android GKI configuration.
- `drivers/Kconfig` — top-level driver menu.

### Findings

1. This branch is 5.10.260, not the phone's stock 5.10.209.
2. The fetched `gki_defconfig` enables `CONFIG_KPROBES=y`, `CONFIG_MODULES=y`, `CONFIG_MODULE_UNLOAD=y`, `CONFIG_MODVERSIONS=y`, `CONFIG_CFI_CLANG=y`, and `CONFIG_LTO_CLANG_FULL=y`.
3. The fetched GKI defconfig does not contain a `CONFIG_KSU` entry. This does not rule out a separate KernelSU/KernelSU Next patch or integration branch; it means this file alone does not demonstrate KSUN integration.
4. The repository-level code search did not return indexed matches for `CONFIG_KSU`, `mt6789`, or `gki_defconfig`. Search-index absence is not proof that the source tree lacks those strings.
5. The README and top-level Kconfig are consistent with a common-kernel source tree, not proof of a complete TECNO MT6789 vendor kernel source.

### Assessment

This branch is useful as a modern Android 12 GKI reference, but it is not an exact stock-kernel source match and the inspected config does not prove that KSUN is already integrated. It should not be treated as a ready-to-use kernel for the current HiOS V782 installation.

No image was modified, repacked, or flashed.


## 11. Exact Android GKI release target 5.10.209 found (2026-12-15)

A new public build-pipeline reference was found:

- Repository: https://github.com/Enginex0/Super-Builders
- Kernel directory: https://github.com/Enginex0/Super-Builders/tree/main/android12-5.10
- Workflow: https://github.com/Enginex0/Super-Builders/blob/main/.github/workflows/kernel-custom.yml
- KSUN workflow: https://github.com/Enginex0/Super-Builders/blob/main/.github/workflows/build-ksu-next.yml

### What is confirmed

1. The workflow explicitly lists `android12-5.10.209 (2024-05)` as a selectable target.
2. The workflow's default KSU variant is `KernelSU-Next`.
3. The KSUN build workflow initializes Google's Android kernel manifest at:
   `https://android.googlesource.com/kernel/manifest`
   using branch naming `common-android12-5.10-2024-05`.
4. The repository's `android12-5.10/defconfig.fragment` sets `CONFIG_KSU=y` and KSU-related options.
5. The directory README says these are patches/configuration applied to Google's stock GKI source and compiled by CI.

### Important limitations

- This is a generic Google GKI build pipeline, not a TECNO LH7n vendor kernel source tree.
- The workflow's generated boot artifacts are not validated for the POVA 5's MediaTek vendor modules, DTB/DTBO, boot/vendor_boot arrangement, or HiOS V782.
- The stock kernel release suffix `g7c6bbcca33e1` was not proven to be the exact source commit used by this pipeline. The match established here is the Android 12 / 5.10.209 / 2024-05 GKI release target, not a byte-for-byte source match.
- The pipeline offers extra SUSFS/ZeroMount and performance options. Their presence does not make them necessary for KernelSU Next itself and they have not been assessed for this phone.

### Assessment

This is the strongest exact-version GKI source/build lead found so far for further static research: Android 12 GKI 5.10.209 (2024-05) with an explicit KernelSU-Next build path.

It is **not** a ready-to-use POVA 5 kernel and does not justify using its boot image on LH7n. Device-specific integration and compatibility remain unverified.

No workflow was triggered, no artifact was built or downloaded, and no device image was changed or flashed.


## 12. LH7n device-tree confirms split GKI + MediaTek module dependency (2026-12-15)

Inspected MillenniumOSS device tree at commit `996797e841abdbb73c1cc2b5579b384ad8be1efc`:

- Source: https://github.com/MillenniumOSS/android_device_tecno_LH7n/blob/996797e841abdbb73c1cc2b5579b384ad8be1efc/BoardConfig.mk
- Declares `BOARD_BOOT_HEADER_VERSION := 4`, `BOARD_USES_GENERIC_KERNEL_IMAGE := true`, `BOARD_KERNEL_SEPARATED_DTBO := true`, and `BOARD_INCLUDE_DTB_IN_BOOTIMG := true`.
- Selects `LOCAL_KERNEL := $(COMMON_GKI_PATH)/chihiro/Image.gz`.
- Separately supplies vendor-ramdisk modules and vendor_dlkm modules from the LH7n kernel-assets repository.
- Uses prebuilt DTBO and DTB assets from the LH7n kernel-assets repository.
- Sets platform `mt6789` and partition sizes of 64 MiB for boot and vendor_boot, 8 MiB for DTBO.

The matching kernel-assets metadata:
- https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel/blob/6c49453ea43dca1e514ca22230b3a42e88a6234c/vendor_dlkm/modules.load
- https://github.com/MillenniumOSS/android_device_tecno_LH7n-kernel/blob/6c49453ea43dca1e514ca22230b3a42e88a6234c/vendor_dlkm/modules.dep
- The vendor_dlkm list includes MTK-specific modules for Mali/GPU, GED, FPSGO, cpufreq_sugov_ext, thermal, audio, modem/CCCI, camera and other MT6789 subsystems.
- The ramdisk module list includes MT6789 clocks, IOMMU, display, storage, PMIC, USB and other platform drivers.

### Interpretation

This is concrete evidence that the community LH7n ROM build uses a generic/common GKI kernel image together with a device-specific module/DTB/DTBO set. It makes the GKI route technically relevant to LH7n.

However, this does not prove that Google's 5.10.209 (2024-05) build pipeline is interchangeable with the Millennium `chihiro` kernel, nor that the exact stock V782 module binaries will load against an arbitrary 5.10.209 GKI build. The device-tree is a community ROM configuration, not a validation report for stock HiOS V782.

No exact KMI comparison was possible from public text metadata alone. A defensible comparison requires the stock kernel's `Module.symvers`/exported symbol CRCs and the corresponding vendor module `vermagic`/symbol-version requirements, or equivalent build outputs. Kernel release text alone is insufficient.

No build, download, boot image change, or flash was performed.


## 13. KMI evidence check and preferred LH7n research base (2026-12-15)

Further checks were made against the public MillenniumOSS LH7n kernel-assets repository and common-kernel source.

### Public artifacts checked

- LH7n assets branch `sixteen-mck` exposes text metadata:
  - `vendor_dlkm/modules.load`
  - `vendor_dlkm/modules.dep`
  - `ramdisk/modules.load`
- These enumerate a large MT6789 vendor module set, including GPU/Mali, GED, FPSGO, cpufreq, thermal, camera, audio, modem/CCCI, clocks, IOMMU, display, PMIC and storage.
- No `Module.symvers`, `modules.symbols`, `vermagic`, or `kernel.release` metadata was found through the repository's indexed public files.
- Millennium common-kernel branch `android12-5.10` Makefile reports 5.10.260; its GKI defconfig enables `CONFIG_MODULES=y`, `CONFIG_MODVERSIONS=y`, `CONFIG_KPROBES=y`, CFI and LTO. This branch is not the LH7n `chihiro` branch.
- The LH7n BoardConfig selects `device/millennium/common-kernel/chihiro/Image.gz`, not the generic `android12-5.10` branch image.

### KMI conclusion

A real KMI comparison cannot be completed from the currently exposed text metadata. It requires the stock V782 kernel's symbol CRC/export data and the candidate kernel's corresponding data, plus module vermagic/symbol requirements. Module filenames and Linux version strings are not enough.

### Preferred research direction

For LH7n, the device-specific Millennium `chihiro` GKI line is a more relevant research baseline than an unrelated generic GKI prebuilt. The known source history indicates `chihiro-rebase` was 5.10.257, which is newer than the stock 5.10.209. This makes it a platform-layout reference, not a proven drop-in replacement for stock V782.

The generic Google 5.10.209 KSUN workflow remains useful as a reference for the KSUN integration mechanism, but its output must not be treated as an LH7n image.

No binary artifacts were downloaded, no build was started, and no device image was changed or flashed.


## 14. KSUN integration evidence in Millennium chihiro branch (2026-12-15)

Checked the currently visible `chihiro-main` branch in `MillenniumOSS/android_kernel_common_millennium_android12-5.10`:

- Makefile reports Linux 5.10.275.
- GitHub code search for `KernelSU` and `KSU` in the repository returned no relevant integration files.
- GitHub commit search for `KernelSU` did not find an integration commit in this repository.
- This is not proof that no downstream KSUN patch exists elsewhere or in another branch; it only means no public evidence was found through the inspected branch/index.

### Updated direction

The Millennium chihiro line is the best LH7n-specific GKI layout reference found, but current public evidence does not establish that it already includes KernelSU Next. The exact stock V782 5.10.209 remains the reference target. A safe KSUN integration would require a source-level patch/rebase assessment and symbol compatibility validation; neither is established yet.

Do not use the 5.10.275 chihiro image as a replacement for the stock 5.10.209 kernel. No build or flashing was performed.


## 15. Enginex0/Super-Builders: exact 5.10.209 KSUN workflow confirmed (2026-12-15)

Inspected the public workflow files directly.

### Confirmed
- `.github/workflows/kernel-a12-5.10.yml` contains sublevel `209` with OS patch level `2024-05` under the `build-ksu-next` matrix.
- `KernelSU-Next` is an explicit selectable variant.
- `android12-5.10/defconfig.fragment` sets `CONFIG_KSU=y`.
- `.github/workflows/build-ksu-next.yml` initializes Google's Android kernel manifest at `https://android.googlesource.com/kernel/manifest` using branch `common-android12-5.10-2024-05`.
- It then obtains KernelSU-Next from its stable setup script and applies KSUN/SUSFS/ZeroMount-related patch steps.
- The build workflow packages an AnyKernel3 artifact.

### Critical limits for TECNO LH7n
- This is a generic Google GKI source build, not a TECNO/MediaTek LH7n vendor-kernel build.
- The workflow's default `device_codename` is `lake`; the workflow's own description says `generic` means no identity spoofing. Neither is evidence of LH7n device support.
- The pipeline's config fragment adds more than KSUN: SUSFS, networking options, ZRAM/LZ4K, overlayfs options and optional KPM/other patches. A resulting artifact is therefore not a minimal KSUN-only kernel.
- The workflow does not establish that the POVA 5's stock V782 vendor modules, DTB/DTBO, boot/vendor_boot ramdisk layout, or KMI will match the generated image.
- Matching `5.10.209` and the `2024-05` GKI branch is useful source-version alignment, but does not prove exact source commit identity with stock release `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`.

### Conclusion
This is a confirmed reference implementation for integrating KernelSU-Next into Google's Android 12 / 5.10.209 GKI source. It is not a confirmed POVA 5 kernel or a safe drop-in boot image. Keep it as a source/patch audit reference only; do not treat its packaged artifact as compatible with LH7n.


## 16. Super-Builders device-profile and artifact audit correction (2026-12-15)

A second-pass inspection of the exact workflow and profile files refines section 15.

### Exact workflow paths and profile resolution

- The manually selectable workflow is `.github/workflows/kernel-custom.yml` (not `.github/workflows/kernel-a12-5.10.yml`).
- It parses the selected target and resolves a device profile using Android version and kernel major/minor version.
- `device-profiles.json` currently contains only:
  - `lake`: Xiaomi Redmi 14C, Android 12, kernel 5.10, sublevel 209, SPL 2024-05.
  - `lake_a15`: Redmi 14C, Android 15, kernel 6.6.58.
- The `lake` profile's stock release suffix is exactly:
  `-android12-9-00016-g7c6bbcca33e1-ab12029497`
  and its compiler/version metadata also resembles the stock release string observed on the user's POVA 5.
- Therefore, when this pipeline resolves Android 12 / 5.10.209, it can associate the build with the `lake` (Redmi 14C) identity profile. This is a profile match based on kernel version, not detection or support for TECNO LH7n.
- The KSUN workflow's “Set Stock Build Identity” step rewrites `scripts/setlocalversion` and compile identity strings. This changes reported kernel identity; it does not add Redmi/TECNO device drivers, DTB/DTBO, vendor modules, or device-specific boot configuration.

### Build output scope

- The KSUN workflow initializes Google's common kernel manifest branch `common-android12-5.10-2024-05`.
- It sets up KernelSU-Next, applies its configured patch set and merges the generic `defconfig.fragment`.
- It then takes the built generic arm64 `Image` and copies it into a pre-downloaded AnyKernel3 template.
- The inspected workflow does not fetch the LH7n device tree, LH7n DTB/DTBO assets, or the user's V782 vendor module set as part of this build path.
- The default fragment enables more than KSUN, including SUSFS-related toggles, networking options, ZRAM/LZ4K and overlayfs settings. It is not a minimal KSUN-only configuration.

### Corrected assessment

The pipeline has a useful exact GKI branch target and a KSUN integration recipe, and the stock release suffix overlap is a useful clue that both devices may share a common GKI release lineage. However, the `lake` profile mapping is not evidence that the generated image supports LH7n. The pipeline is still generic GKI output, and its AnyKernel3 artifact must not be treated as a POVA 5-compatible package.

The decisive unresolved items remain LH7n-specific KMI/module compatibility, DTB/DTBO and boot/vendor_boot integration, and exact stock V782 source/build provenance. No workflow was triggered, no artifact was downloaded, and no device image was changed or flashed.


## 17. OnePlus Pad Go MT6789 / 5.10.209 KSUN source lead (2026-12-15)

A more device-relevant public source lead was found through the WildKernels OnePlus build matrix.

### Exact source and build references

- Official kernel source: https://github.com/OnePlusOSS/android_kernel_oneplus_mt6789/tree/oneplus/mt6789_u_14.0.0_onepluspad_go
- Official kernel Makefile on that branch reports:
  `VERSION = 5`, `PATCHLEVEL = 10`, `SUBLEVEL = 209`.
- WildKernels device profile: https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/blob/main/configs/a14/OP-PAD-GO.json
- WildKernels manifest: https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/blob/main/manifests/a14/oneplus_pad_go_u.xml
- WildKernels build workflow: https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/blob/main/.github/workflows/build-kernel-release.yml
- WildKernels build action: https://github.com/WildKernels/OnePlus_KernelSU_SUSFS/blob/main/.github/actions/build-kernel/action.yml

### What is confirmed

1. OnePlus Pad Go is identified in the profile as Helio G99 / MT6789, Android 14 userspace, Android 12 kernel branch, Linux 5.10.
2. The manifest fetches the OnePlusOSS MT6789 kernel source branch `oneplus/mt6789_u_14.0.0_onepluspad_go`, plus a separate OnePlus MT6789 kernel-modules repository.
3. The same source branch's Makefile reports Linux 5.10.209, matching the user's stock kernel sublevel.
4. WildKernels' action has an explicit `KSUN` selection path and injects `CONFIG_KSU=y`, then applies SUSFS patches when enabled.
5. The profile enables many optional changes (SUSFS, optimization, DroidSpaces-related changes, BBG, BBR/BBRv3, TTL, IP set, NTSync, USB/ADB gate, SDP charging). It is not a minimal KSUN-only recipe.
6. WildKernels' compatibility page states that its kernels are built on OnePlus official source and are expected to work only on stock OnePlus ROMs. Its verified cross-brand device list does not include TECNO LH7n or POVA 5.

### Why this is useful for LH7n research

This is a substantially better MT6789/5.10.209 source reference than a generic Google GKI image pipeline: it is a full MediaTek/OnePlus kernel source tree with a working KSUN build path. It can help identify the KSUN integration method and compare common MT6789 driver families.

### Why it is not a POVA 5 kernel

- OnePlus Pad Go and TECNO POVA 5 are different devices, despite sharing MT6789/Helio G99 and kernel sublevel.
- The OnePlus tree includes OnePlus/Oplus-specific device drivers, configuration, interfaces, modules and hardware assumptions.
- Its companion module repository is for OnePlus Pad Go, not TECNO LH7n.
- No evidence was found that its DTB/DTBO, vendor modules, boot/vendor_boot ramdisk, or KMI match the user's HiOS V782 firmware.
- The WildKernels compatibility page explicitly limits expected compatibility to stock OnePlus ROMs and does not list LH7n as a verified cross-brand device.

### Current assessment

Keep this source as a **MT6789 + Linux 5.10.209 KSUN integration reference**, not as a candidate image to install. It gives us a practical way to study how KSUN is integrated into a MediaTek vendor kernel, but does not establish a safe route to replace or patch the user's stock kernel. The next static comparison should focus on the OnePlus and LH7n source/config boundaries and vendor module/KMI evidence; do not transplant the OnePlus device modules or boot artifacts.

No build was triggered, no binary was downloaded, and no device image was changed or flashed.


## 18. Static comparison: OnePlus Pad Go MT6789 source vs Millennium LH7n device layout (2026-12-15)

### OnePlus source configuration findings

Reviewed the official OnePlus branch:
`OnePlusOSS/android_kernel_oneplus_mt6789`, ref `oneplus/mt6789_u_14.0.0_onepluspad_go`.

- Its Makefile explicitly reports Linux 5.10.209.
- The fetched `arch/arm64/configs/gki_defconfig` contains `CONFIG_KPROBES=y`, `CONFIG_MODULES=y`, `CONFIG_MODULE_UNLOAD=y`, and `CONFIG_MODVERSIONS=y`.
- That generic GKI defconfig does not contain a `CONFIG_KSU` entry in the fetched file. WildKernels' build action separately selects KSUN and performs its KSUN integration; therefore the source defconfig alone is not the whole build configuration.
- The source tree includes MediaTek MTK GPU configuration and driver infrastructure, including `CONFIG_MTK_GPU_SUPPORT` and `CONFIG_MTK_GPU_MT6789_SUPPORT` symbols in its GPU Kconfig.
- The WildKernels Pad Go profile is not KSUN-only: it enables SUSFS, optimization, DS/BBG/BBR/BBRv3, TTL, IP set, NTSync and other optional features. It must not be treated as a minimal transplant recipe.
- The Pad Go manifest fetches both `android_kernel_oneplus_mt6789` and a separate `android_kernel_modules_oneplus_mt6789` repository at the Pad Go branch. This is another sign that its source/module package is device-specific.

### Millennium LH7n layout findings

Reviewed Millennium's LH7n `BoardConfig.mk` and kernel-assets branch `sixteen-mck`.

- LH7n build configuration selects a common GKI `Image.gz` from `device/millennium/common-kernel/chihiro`.
- LH7n DTB and DTBO are supplied separately from `android_device_tecno_LH7n-kernel`.
- LH7n vendor ramdisk modules and vendor_dlkm modules are loaded from separate device-specific lists.
- The LH7n module set contains tightly connected MediaTek/Transsion components, including `mali_kbase_mt6789.ko`, `ged.ko`, `gpueb.ko`, `mtk_gpu_hal.ko`, `mtk_gpufreq_wrapper.ko`, `mtk_gpu_qos.ko`, `fpsgo.ko`, `mtk_fpsgo.ko`, `cpufreq_sugov_ext.ko`, `scheduler.ko`, `cpuqos_v3.ko`, `mtk_core_ctl.ko`, camera, audio, modem, thermal, display and Transsion-specific modules.
- `modules.dep` confirms cross-dependencies among GPU, FPSGO, CPU/power and thermal modules. These dependencies make compatibility with the kernel's exported symbols and KMI essential.

### What can and cannot be carried across

**Potentially reusable research knowledge:**
- KSUN's kernel-side integration method and configuration requirements.
- The generic KPROBES/MODULES/MODVERSIONS capability checklist.
- The MT6789 driver family names and subsystem boundaries for comparison.

**Not established as reusable:**
- OnePlus Pad Go defconfig values as a complete LH7n config.
- OnePlus DTB/DTBO, vendor modules, module load order, module dependencies, boot image or vendor_boot contents.
- OnePlus kernel's exported symbol CRCs/KMI matching HiOS V782.
- A working cross-brand boot configuration.

### Updated assessment

The strongest architecture lead remains Millennium's LH7n device tree plus its common GKI kernel base, while the OnePlus Pad Go tree is a useful MT6789/5.10.209 reference for understanding MediaTek code and KSUN integration. They are different kernel packaging/source layouts: OnePlus supplies a device-specific MTK kernel and matching module repository, whereas Millennium's LH7n build uses a shared GKI Image with separate LH7n DTB/DTBO and vendor modules.

The safest research direction is therefore to keep LH7n's own DTB/DTBO and vendor-module/KMI boundary intact and investigate KSUN integration against the correct common-kernel source lineage. No evidence currently proves that the OnePlus kernel can replace the Millennium common GKI image or the user's V782 stock kernel.

No build was triggered, no binary was downloaded, and no device image was changed or flashed.


## 19. Millennium Chihiro lineage correction and current prebuilt pin (2026-12-15)

A fresh audit of the common-kernel README and its commit history reveals that the earlier description of Chihiro as simply built from `chihiro-rebase` is stale for the currently published prebuilt.

### Confirmed current prebuilt provenance

The latest common-prebuilt update commit inspected is:
https://github.com/MillenniumOSS/android_device_millennium_common-kernel/commit/992ccd685dcec356a3348e22b679750dcef2751e

Its commit message explicitly pins Chihiro to:
- Repository: `MillenniumOSS/android_kernel_common_millennium_android12-5.10`
- Branch: `chihiro-main`
- Source commit: `64f3fa590c50062bfba48099084a218be27ce7db`

The previous prebuilt update (commit `80c21ce7bd7d8a8148e2852155682b832ccc8fc2`) pinned Chihiro to source commit `cdf83a2ca4c94793da6fdb884ec77c4bd81dd2fe` on the same `chihiro-main` branch.

The current `chihiro-main` Makefile reports:
```make
VERSION = 5
PATCHLEVEL = 10
SUBLEVEL = 275
```

The current branch's fetched `gki_defconfig` contains:
```text
CONFIG_KPROBES=y
CONFIG_MODULES=y
CONFIG_MODVERSIONS=y
CONFIG_CFI_CLANG=y
CONFIG_LTO_CLANG_FULL=y
```
No `CONFIG_KSU` entry was found in that fetched defconfig, and repository code search did not return a KSUN integration hit. This is not conclusive proof that no external build-time patch exists, but no direct KSUN integration has been verified in this source branch.

### Important README/history discrepancy

The common-prebuilt README at commit `992ccd685dcec356a3348e22b679750dcef2751e` still describes Chihiro as built from the older `chihiro-rebase` branch. That older branch's Makefile reports 5.10.257. However, the later prebuilt update commit message explicitly identifies `chihiro-main` and pins source commit `64f3fa590c50062bfba48099084a218be27ce7db`, whose branch Makefile is 5.10.275.

Therefore:
- `chihiro-rebase` / 5.10.257 is a historical source lead.
- `chihiro-main` / 5.10.275 is the verified source lineage for the current prebuilt update inspected.
- Neither is the stock V782 kernel version 5.10.209.
- Millennium's common-kernel README explicitly describes Chihiro as intended for devices including LH7n, but this is community-ROM platform evidence, not proof of compatibility with stock HiOS V782.

### Updated assessment

The preferred Millennium research reference is now the exact pinned `chihiro-main` source commit above, not the older `chihiro-rebase` branch. Its generic GKI config has the relevant KPROBES/module/versioning features, but KSUN integration and stock V782 KMI compatibility remain unverified.

No kernel was built, downloaded, repacked, or flashed.


## 20. Additional LH7n kernel-asset repository and README audit (2026-12-15)

A separate repository was found:
https://github.com/kaii-lb/device_tecno_LH7n_kernel

This is **not a complete kernel source tree**. Its root README is absent, and the inspected content includes a `kernel-headers/` subtree plus LH7n ramdisk/vendor_dlkm module metadata and device kernel assets.

### Header snapshot identity

The repository's `kernel-headers/Makefile` reports:
```make
VERSION = 5
PATCHLEVEL = 10
SUBLEVEL = 198
```
The generated release header reports:
```c
#define UTS_RELEASE "5.10.198-android12-9-00081-g409fe6c1ec1a-ab11052937"
```

This is a **5.10.198 Android common-kernel header snapshot**, not the user's stock 5.10.209 kernel and not a full source checkout. It is useful as historical LH7n build metadata only. GitHub searches in this repository did not find `Module.symvers` or `modules.symbols`; the presence of generic `vermagic.h` source does not establish actual module vermagic values.

The repository does contain LH7n-related module lists and dependency metadata, including MT6789 modules, but these do not supply the missing stock V782 KMI symbol CRC data.

### README checks and source lineage

The Millennium common-kernel README still describes Chihiro as built from `android_kernel_common_android12-5.10/tree/chihiro-rebase`. Its later prebuilt update commits, however, explicitly pin newer Chihiro prebuilts to `android_kernel_common_millennium_android12-5.10/tree/chihiro-main`. The most recent inspected pin identifies source commit `9add9ee08effbffdefb1fbffa3295b4b9c84eb17` (prebuilt update commit `14d2dedef807e71a7f219b5c4475ec3a2aec951e)); the branch Makefile reports 5.10.275. The README therefore documents the original/historical source lineage, while commit messages document later prebuilt provenance.

### Device-tree README caveat

The LH7n device-tree README identifies the POVA 5 and basic Helio G99 specifications, but the same README content and SHA are present in several forks. It is descriptive device documentation, not evidence of kernel source provenance or stock V782 compatibility.

### Current conclusion

No public complete TECNO/Transsion LH7n 5.10.209 kernel source or V782 `Module.symvers` has been found in this pass. The 5.10.198 header snapshot is too old and incomplete to serve as a KMI match. Chihiro is an LH7n-targeted GKI reference, but its currently pinned 5.10.275 source is not interchangeable with stock V782.

No image was built, modified, downloaded, or flashed.

## 21. Additional MT6789 kernel source repositories and OnePlus branch verification (2026-12-15)

A further GitHub repository search found additional MT6789 kernel trees:

| Repository | Inspected Makefile | Finding |
|---|---|---|
| https://github.com/HelloVolla/android_kernel_volla_mt6789 | volla-12.1 | Linux 5.10.160; full kernel source repository, but older than stock LH7n 5.10.209 |
| https://github.com/realme-kernel-opensource/realme_10_mt6789-AndroidS-kernel-source | master | Linux 5.10.101; older MT6789 source reference |
| https://github.com/OnePlusOSS/android_kernel_oneplus_mt6789 | oneplus/mt6789_u_14.0.0_onepluspad_go | Linux 5.10.209; exact version/sublevel match, but OnePlus Pad Go platform source |

### README review

The README files fetched from the Volla, Realme and OnePlus repositories contain the standard Android Common Kernel patch-submission guide. They do not provide device-specific build instructions or establish compatibility with TECNO LH7n. Repository classification is therefore based on the actual source tree and Makefile, not the generic README text.

### OnePlus branch distinction

The OnePlus repository has multiple Android-generation branches. Its default branch at the time of inspection is oneplus/mt6789_t_13.2.0_onepluspad_go, whose Makefile reports 5.10.168. The separate branch oneplus/mt6789_u_14.0.0_onepluspad_go was fetched explicitly and reports:

    VERSION = 5
    PATCHLEVEL = 10
    SUBLEVEL = 209

This confirms that the Android 14 OnePlus Pad Go branch is a real 5.10.209 source tree. It does not mean the default branch is 5.10.209, and it does not make the OnePlus kernel a TECNO kernel.

### KSUN and KMI evidence

The OnePlus kernel source search did not return an indexed CONFIG_KSU entry in the source tree. The previously inspected WildKernels build action adds CONFIG_KSU=y during its build workflow, so KSUN integration is supplied by the external build process rather than proven by the generic defconfig alone.

A repository search for Module.symvers found kernel build-system references and documentation, not a checked-in generated symbol-version file for the OnePlus Pad Go branch. The kernel build documentation explains that modules_prepare alone does not generate Module.symvers when CONFIG_MODVERSIONS is enabled; a full kernel build is required. No corresponding generated file was found for stock LH7n V782 either.

### Assessment

- OnePlus Pad Go U branch is a valuable exact Linux 5.10.209 / MT6789 source reference for static comparison.
- Volla and Realme trees provide additional MT6789 driver/source references, but their inspected kernel sublevels (5.10.160 and 5.10.101) are older.
- None of these repositories is an identified TECNO LH7n V782 source tree.
- The OnePlus branch's version match does not establish matching vendor module ABI, DTB/DTBO, boot configuration, or Transsion-specific integration.
- The exact stock V782 KMI remains unresolved because stock symbol CRC/build outputs are not publicly available in the inspected sources.

No kernel was built, downloaded, repacked, or flashed.

## 22. Exact AOSP GKI 5.10.209 tag independently verified (2026-12-15)

A separate public device-kernel research repository, xerootg/linux-duoqin-f25pro, pins its AOSP kernel/common submodule to commit:

`f5f23fd864fcc7ed2ba6176e044902afa7131e6b`

Google's kernel/common source confirms this commit is the object of tag:

`android12-5.10.209_r00`

Tag and commit:
https://android.googlesource.com/kernel/common/%2B/refs/tags/android12-5.10.209_r00

The GitHub repository's .gitmodules points common/ to https://android.googlesource.com/kernel/common.git, and its Git tree records the common submodule gitlink at the same commit SHA. This independently verifies that the public AOSP Android 12 GKI 5.10.209 source tag exists and is pinned by another device project.

### Important separation of evidence

The DuoQin Qin F25 project is for MediaTek MT8786, not TECNO POVA 5 / MT6789. Its README reports that its author built the pinned GKI source and compared its own device's stock vmlinux ABI CRCs. That is author-reported evidence for the DuoQin device only; it is not an independent verification of the build artifact and does not establish POVA 5 KMI compatibility.

The exact stock kernel release suffix is also reported by other devices, including MT6789 devices such as Infinix Note 30 and TECNO POVA 6 Neo. This supports the conclusion that the release string belongs to a broadly reused Android 12 GKI 5.10.209 / KMI generation 9 lineage. It does not mean their vendor modules, DTB, or board-specific integration are interchangeable.

### Consequence for the POVA 5 research

The source-search question can now be split more accurately:

1. **Common GKI core source:** an exact public AOSP 5.10.209 tag is identified.
2. **TECNO/Transsion vendor integration:** exact LH7n V782 local patches, KMI symbol CRCs and the full stock vendor-module requirements remain unverified.
3. **KSUN integration:** can be studied against the common GKI source, but this alone does not produce a validated POVA 5 image.

This is a better research base than guessing from an unrelated 5.10.209 kernel. It is still not a ready-made replacement for the stock V782 kernel.

No kernel was built, downloaded, repacked, or flashed in this audit.

## 23. Further MT6789 vendor-source tree found (2026-12-15)

A large source repository was identified and inspected:

- Repository: https://github.com/Anything-at-25-00/kernel_tecno_mt6789
- Branch: vic
- Branch head: 745d1d2ffcbfc3c9622609e9f4b5e1cb480e4f3b
- Makefile: Linux 5.10.243

Unlike the earlier header-only LH7n asset repositories, this is a full kernel source tree. Directly fetched files include:

- arch/arm64/boot/dts/mediatek/mt6789.dts
- arch/arm64/boot/dts/mediatek/k6789v1_64.dts
- arch/arm64/configs/millennium_gki.fragment
- arch/arm64/configs/yunluo_gki.fragment
- drivers/misc/mediatek/Makefile
- drivers/gpu/mediatek/Makefile and GED/Mali driver sources

The Millennium GKI fragment explicitly enables MT6789 platform configuration, including ARCH_MEDIATEK, PINCTRL_MT6789, MTK_PERF_COMMON, MTK_THERMAL, MTK_GPU_SUPPORT and MTK_GPU_MT6789_SUPPORT. The DTS tree also contains Xiaomi/Yunluo-specific board/display/camera files. The latest inspected commit changes Millennium and Yunluo GKI fragments, including MT6789 audio/connectivity options.

### Device relevance

This is useful as a **MediaTek MT6789 vendor-driver reference**, and its Millennium GKI fragment makes it relevant to understanding the community GKI build environment. However:

- Its kernel is 5.10.243, not stock 5.10.209.
- The inspected DTS names identify generic MT6789 and Xiaomi/Yunluo board variants; no LH7n-specific board DTS was identified in the inspected paths.
- The README is the generic Android Common Kernel contribution guide, not a POVA 5 build guide.
- It does not establish that its drivers or config are interchangeable with the user's stock Transsion modules.
- KSUN integration has not been verified in this branch.

A second repository, https://github.com/Anything-at-25-00/android_kernel_tecno_mt6789-test, is an older MediaTek ALPS source line:
- Branch alps-mp-s0.mp1 Makefile: 5.10.101.
- Branch alps-mp-s0.mp1-merged Makefile: 5.10.205.
- The merged branch's latest inspected commit message identifies an Android 12 5.10-2024-03 merge into the ALPS source line.

This is another useful MTK source reference, but neither branch matches stock 5.10.209 V782.

### Updated source map

1. AOSP common tag android12-5.10.209_r00: exact common GKI version baseline.
2. OnePlus Pad Go U branch: full MT6789 source at 5.10.209, but OnePlus-specific.
3. Anything-at-25-00 kernel_tecno_mt6789: full MT6789 vendor-driver tree at 5.10.243, with Millennium/Yunluo configs, not LH7n-specific.
4. MillenniumOSS LH7n device tree and kernel assets: direct LH7n DTB/DTBO/module metadata and GKI build layout, but newer common-kernel source.
5. Exact TECNO LH7n V782 local source delta and stock KMI data: still missing.

No kernel was built, downloaded, repacked, or flashed.


## 24. Chihiro lineage: direct LH7n targeting and KSUN status (2026-12-15)

The README of `MillenniumOSS/android_device_millennium_common-kernel` on branch `seventeen` explicitly documents:

- `chihiro/Image.gz` is built from `MillenniumOSS/android_kernel_common_android12-5.10`, branch `chihiro-rebase`.
- Chihiro is intended for devices that cannot handle MGLRU and explicitly lists LH7n, LG7n, X678B and CK7n.
- Yuuka is described as device-picky and confirmed stable only on LG8n.
- README tells builders to use the LH7n device-tree commit `fb2acc585b56ff5c25ebe8ba5400755b8fa63629` as a reference and set `LOCAL_KERNEL` to the Chihiro prebuilt path.

Source: https://github.com/MillenniumOSS/android_device_millennium_common-kernel/blob/seventeen/README.md

The referenced LH7n BoardConfig at that commit confirms the architecture: GKI kernel image is supplied through `COMMON_GKI_PATH`, while LH7n DTB/DTBO and ramdisk/vendor_dlkm modules are supplied from the separate LH7n kernel-assets tree. This is strong evidence for the community-ROM build layout, not proof of compatibility with stock HiOS V782.

### Chihiro branch/version and KSUN checks

- `MillenniumOSS/android_kernel_common_android12-5.10` branch `chihiro-rebase` Makefile reports Linux 5.10.257.
- Its `gki_defconfig` uses local version `-KagamiChihiro-MillenniumTeam`.
- GitHub code search for `CONFIG_KSU` and `KernelSU` in that repository returned no indexed matches; commit search for `KernelSU` returned none.
- These negative search results do not prove absence of an external build-time patch, but no built-in KSUN integration was verified.
- Do not conflate this older repository's `chihiro-rebase` (5.10.257) / `chihiro-main` (5.10.260) with branches in the separate newer `android_kernel_common_millennium_android12-5.10` repository.

Assessment: Chihiro is the best directly documented Millennium GKI lineage for LH7n found so far, but its inspected source is newer than stock 5.10.209 and does not establish stock V782 KMI compatibility. No image was built, downloaded, modified, repacked, booted or flashed.


## 25. Practical KMI evidence available from a running device (2026-12-15)

Android's official loadable-module documentation explains that with `CONFIG_MODVERSIONS`, CRCs for exported symbol prototypes are stored in the kernel and in modules that consume those symbols. A mismatch causes module loading to fail. The kernel build's `Module.symvers` is generated during compilation and lists exported symbols plus CRCs; it is not normally a standard runtime file installed on a phone.

References:
- https://source.android.com/docs/core/architecture/kernel/loadable-kernel-modules
- https://android.googlesource.com/kernel/common/%2B/b18aa09ef8e78438227d33ab5e938145332e0e03/Documentation/kbuild/modules.rst

For LH7n V782, a safer evidence ladder is:

1. Read-only inventory of existing vendor `.ko` files and their `vermagic` / dependency metadata.
2. If available, inspect module ELF metadata for a `__versions` section. This can expose CRCs for symbols consumed by that module; it is not a complete replacement for the kernel's `Module.symvers`.
3. Compare those module CRCs and symbol names against a matching 5.10.209 candidate build's exported-symbol data, while accounting for the exact config and vendor-specific exports.
4. Treat runtime module-load success/failure as supporting evidence only, not as a substitute for a complete ABI audit.

Android's ABI documentation also clarifies that KMI is branch-specific and limited to explicitly maintained symbol lists; matching the broad Linux version or Android release alone is insufficient:
https://source.android.com/docs/core/architecture/kernel/abi-monitor

Current limitation: no stock V782 `.ko` files, `Module.symvers`, `vmlinux`, or ABI symbol list have yet been collected into this research session. The prior config fragment confirms `CONFIG_MODVERSIONS=y`, but does not by itself reveal the actual stock symbol CRC table. No commands that modify the phone, no build, and no flashing were performed.


## 26. Runtime module-load observation on stock LH7n V782 (2026-12-15)

The user supplied read-only output from the running TECNO POVA 5:

- Running kernel: `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497`.
- Kernel config confirms `CONFIG_MODULES=y`, `CONFIG_MODULE_UNLOAD=y`, `CONFIG_MODVERSIONS=y`, `CONFIG_TRIM_UNUSED_KSYMS=y`, and `CONFIG_KPROBES=y`.
- The following vendor modules were reported present under `/sys/module` (loaded): `mali_kbase_mt6789`, `ged`, `fpsgo`, `mtk_fpsgo`, and `cpufreq_sugov_ext`.
- Their on-disk `modinfo -F vermagic` strings begin with `5.10.209-android12-9-03722-g174995868616-dirty`, which differs from the running kernel's release string.
- Their ELF files contain `__versions` sections.
- `CONFIG_MODULE_FORCE_LOAD` is not set; `CONFIG_MODULE_ALLOW_MISSING_NAMESPACE_IMPORTS` is not set.
- The exported kernel headers archive contains `include/generated/utsrelease.h`, but the initial archive listing did not expose `Module.symvers`.

### Interpretation and limits

This is a valuable runtime observation: the listed modules are currently loaded even though their on-disk vermagic release prefix differs from `uname -r`. Therefore the vermagic string alone is not a reliable compatibility verdict for these vendor modules on this device.

Do not infer from this alone that all module CRCs match or that an arbitrary external kernel will accept these modules. The exact mechanism by which the platform's module-loading path handles the release-string difference has not yet been established. The presence of `__versions` confirms version metadata is embedded in the modules, but the CRC values have not yet been extracted or compared with the running kernel's exported symbols.

### Next read-only evidence to collect

Read `include/generated/utsrelease.h` from the live kheaders archive and inspect module taint/version metadata under `/sys/module`. This may clarify the build-release discrepancy. A full KMI comparison still requires a trustworthy matching export-CRC table (for example, the corresponding build's `Module.symvers`) and symbol-by-symbol comparison.

No kernel was built, modified, repacked, booted or flashed. Research-only.


## 27. User-supplied runtime evidence and Mahiru v6.0 ZIP inspection (2026-12-15)

### Exact stock LH7n V782 identity

The user provided live read-only output confirming:

- `uname -a`: `Linux localhost 5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497 #1 SMP PREEMPT Fri Jun 28 13:58:53 UTC 2024 aarch64 Android`
- `ro.product.device`: `TECNO-LH7n`
- `ro.board.platform`: `mt6789`
- Build fingerprint: `TECNO/LH7n-RU/TECNO-LH7n:14/UP1A.231005.007/250416V782:user/release-keys`
- `/proc/version` was not readable from the user's shell context (Permission denied); `uname -a` provided the release/build identity.

### Live config flags

The user ran a read-only query against `/proc/config.gz`, confirming:

- `CONFIG_KALLSYMS=y`
- `CONFIG_KPROBES=y`
- `CONFIG_MODULES=y`
- `CONFIG_MODVERSIONS=y`

### Loaded vendor modules

The supplied `/proc/modules` output shows a broad active MediaTek/Transsion vendor stack. Notable modules include:

- GPU/performance: `mali_kbase_mt6789`, `ged`, `fpsgo`, `mtk_fpsgo`, `mtk_cm_mgr_mt6789`, `mtk_gpufreq_mt6789`, `cpufreq_sugov_ext`.
- Wi-Fi/Bluetooth/GPS: `wlan_drv_gen4m_6789`, `wmt_drv`, `wmt_chrdev_wifi`, `bt_drv_connac1x`, `gps_pwr`, `gps_drv_stp`.
- Camera: `camera_isp`, `camera_dip_isp6s`, `camera_fdvt_isp51`, `camera_rsc_isp60`, `imgsensor_isp6s`, `camera_mem`, plus sensor/AF drivers.
- Display/touch: `mediatek_drm`, `ft8726_fhdp_dsi_vdo_dsc_tm_tm_120hz_lh7n`, `ili7807s_fhdp_dsi_vdo_dsc_txd_boe_120hz_lh7n`, `transsion_touch`, `mtk_panel_ext`.
- Also extensive MT6789 audio, modem/CCCI, charging, thermal, memory/IOMMU, secure-world and platform modules.

This is evidence that the stock system relies on a substantial vendor-specific module stack. It does not by itself reveal the modules' complete imported symbol CRC list.

### Mahiru v6.0 Snowdrop ZIP: user-performed static inspection

Archive: `Mahiru-v6.0-Snowdrop-KSUN.zip` (about 20 MB).

- SHA-256: `5c135dbbae3281b9ad15b94bd6f8c6eab6e5a88ceb8f5e3eb38590b7eafe1468`
- Contains a raw `Image` of 38,816,676 bytes and an AnyKernel3 installer.
- Embedded kernel release: `5.10.246-Mahiru-v6.0-Snowdrop-MillenniumTeam+`.
- Build compiler: Android Clang 19.0.1 / LLD 19.0.1.
- Build date: 2025-11-20 13:34:10 UTC.
- Embedded strings contain KernelSU messages; this supports the presence of KernelSU code in the kernel image, but does not alone identify its exact revision.
- An additional embedded base string is `5.10.198-android12-9-00019-g6efebf1322d6-ab11471183`. This differs from the user's stock `5.10.209-android12-9-00016-g7c6bbcca33e1-ab12029497` and is not proof of shared vendor KMI.

Installer facts from the user's extracted `anykernel.sh`:

- `BLOCK=boot`
- `IS_SLOT_DEVICE=1`
- `do.devicecheck=0` (device check disabled)
- `do.modules=0` (no replacement module payload)
- `do.systemless=1`
- Runs `split_boot` then `flash_boot`.

The ZIP's README is the generic AnyKernel3 template documentation, not a device support list. The local archive inspection did not establish the LH7n device assertion, DTB selection, or stock V782 KMI compatibility. Community reports of LH7n testing remain relevant but do not validate this exact V782 firmware.

### Updated conclusion

Mahiru v6.0 is a real ARM64 5.10.246 image with KernelSU-related code and a community-reported LH7n test history. Its installer, however, disables device checking, targets the boot partition on an A/B device, and does not replace the proprietary vendor modules. Stock LH7n V782 has `CONFIG_MODVERSIONS=y` and a large loaded MT6789/Transsion module stack. Compatibility of those modules with Mahiru's exported symbols/CRCs remains unknown.

**Status: research-only; do not flash on stock V782.** Next useful evidence is a read-only extraction of stock vendor `.ko` ELF `__versions` metadata and a trustworthy candidate `Module.symvers`/export CRC table. No kernel was built, repacked, booted or flashed during this audit.
