#!/bin/sh
# Read-only verifier for the exact Chihiro source revision used by the published Image.gz.
# Run from the root of a clean Millennium Chihiro kernel source checkout.
set -eu

EXPECTED_REV="64f3fa590c50062bfba48099084a218be27ce7db"
EXPECTED_ABI_LAYOUT_CRC="0x7c24b32d"
ROOT="$(pwd)"
fail=0

pass() { printf '[PASS] %s\n' "$*"; }
stop() { printf '[STOP] %s\n' "$*"; fail=1; }

if ! git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo '[STOP] Current directory is not a Git worktree.'
  exit 2
fi

actual_rev="$(git -C "$ROOT" rev-parse HEAD)"
if [ "$actual_rev" = "$EXPECTED_REV" ]; then
  pass "Source commit pinned: $actual_rev"
else
  stop "Wrong source commit: $actual_rev (expected $EXPECTED_REV)"
fi

if [ -f Makefile ] &&
   grep -Eq '^VERSION[[:space:]]*=[[:space:]]*5$' Makefile &&
   grep -Eq '^PATCHLEVEL[[:space:]]*=[[:space:]]*10$' Makefile &&
   grep -Eq '^SUBLEVEL[[:space:]]*=[[:space:]]*275$' Makefile; then
  pass 'Kernel Makefile version is 5.10.275'
else
  stop 'Kernel Makefile does not identify Linux 5.10.275'
fi

DEFCONFIG="arch/arm64/configs/gki_defconfig"
for option in CONFIG_KPROBES CONFIG_MODULES CONFIG_MODULE_UNLOAD CONFIG_MODVERSIONS CONFIG_EXT4_FS CONFIG_LTO_CLANG_FULL CONFIG_CFI_CLANG; do
  if grep -Fqx "$option=y" "$DEFCONFIG"; then
    pass "$option=y"
  else
    stop "$option is not explicitly enabled in gki_defconfig"
  fi
done

ABI="android/abi_gki_aarch64.xml"
if [ -f "$ABI" ] && grep -Eq "<elf-symbol name='module_layout'.*crc='$EXPECTED_ABI_LAYOUT_CRC'" "$ABI"; then
  pass "GKI ABI XML contains module_layout CRC $EXPECTED_ABI_LAYOUT_CRC"
else
  stop 'Expected ABI XML/module_layout CRC was not found'
fi

BUILD_CONFIG="build.config.gki.aarch64"
for required in 'ABI_DEFINITION=android/abi_gki_aarch64.xml' 'android/abi_gki_aarch64_mtk' 'android/abi_gki_aarch64_transsion' 'KMI_SYMBOL_LIST_STRICT_MODE=' 'KMI_ENFORCED=1' 'TRIM_NONLISTED_KMI='; do
  if grep -Fq "$required" "$BUILD_CONFIG"; then
    pass "Build config includes $required"
  else
    stop "Build config is missing $required"
  fi
done

if grep -Eq 'CONFIG_KSU|kernelsu' drivers/Makefile drivers/Kconfig; then
  stop 'KSUN integration already appears in drivers/Makefile or drivers/Kconfig; review before proceeding'
else
  pass 'No pre-existing KSUN entry in drivers/Makefile or drivers/Kconfig'
fi

if [ "$fail" -eq 0 ]; then
  echo '[RESULT] SOURCE PREFLIGHT PASSED. This is not a build or device compatibility approval.'
  echo '[INFO] No source files were changed; no build, module load, boot, or flash was performed.'
  exit 0
else
  echo '[RESULT] SOURCE PREFLIGHT FAILED. Do not apply integration changes.'
  exit 2
fi
