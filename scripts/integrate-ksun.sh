#!/bin/sh
# Reproducible, pinned KernelSU-Next source integration.
# Run from the root of a clean Android common kernel source tree.
set -eu

CHIHRO_SOURCE_REV="64f3fa590c50062bfba48099084a218be27ce7db"
KSUN_REV="27f6c02a92446178d48e685abb76899e4be0562d"
KSUN_DIR="$(pwd)/KernelSU-Next"

ACTUAL_SOURCE_REV="$(git rev-parse HEAD 2>/dev/null || true)"
if [ "$ACTUAL_SOURCE_REV" != "$CHIHRO_SOURCE_REV" ]; then
  echo "ERROR: this integration is pinned to Chihiro source $CHIHRO_SOURCE_REV; current source is $ACTUAL_SOURCE_REV" >&2
  echo "Run scripts/check-chihiro-source.sh first and use the exact verified source checkout." >&2
  exit 8
fi
if ! grep -Eq '^SUBLEVEL[[:space:]]*=[[:space:]]*275
if [ -d "common/drivers" ]; then
  DRIVER_DIR="$(pwd)/common/drivers"
elif [ -d "drivers" ]; then
  DRIVER_DIR="$(pwd)/drivers"
else
  echo "ERROR: run this script from the kernel source root (drivers/ not found)." >&2
  exit 2
fi

MAKEFILE="$DRIVER_DIR/Makefile"
KCONFIG="$DRIVER_DIR/Kconfig"

if [ -e "$DRIVER_DIR/kernelsu" ] && [ ! -L "$DRIVER_DIR/kernelsu" ]; then
  echo "ERROR: $DRIVER_DIR/kernelsu already exists and is not a symlink; refusing to overwrite." >&2
  exit 3
fi

if [ ! -d "$KSUN_DIR/.git" ]; then
  if [ -e "$KSUN_DIR" ]; then
    echo "ERROR: $KSUN_DIR exists but is not a Git checkout." >&2
    exit 4
  fi
  git clone --no-checkout https://github.com/KernelSU-Next/KernelSU-Next.git "$KSUN_DIR"
fi

REMOTE="$(git -C "$KSUN_DIR" remote get-url origin)"
case "$REMOTE" in
  https://github.com/KernelSU-Next/KernelSU-Next.git|https://github.com/KernelSU-Next/KernelSU-Next)
    ;;
  *)
    echo "ERROR: unexpected KernelSU-Next origin: $REMOTE" >&2
    exit 5
    ;;
esac

git -C "$KSUN_DIR" fetch --depth 1 origin "$KSUN_REV"
git -C "$KSUN_DIR" checkout --detach FETCH_HEAD
ACTUAL="$(git -C "$KSUN_DIR" rev-parse HEAD)"
if [ "$ACTUAL" != "$KSUN_REV" ]; then
  echo "ERROR: KSUN revision mismatch: expected $KSUN_REV, got $ACTUAL" >&2
  exit 6
fi

RELATIVE_KSU="$(realpath --relative-to="$DRIVER_DIR" "$KSUN_DIR/kernel")"
if [ ! -L "$DRIVER_DIR/kernelsu" ]; then
  ln -s "$RELATIVE_KSU" "$DRIVER_DIR/kernelsu"
fi

if ! grep -Fq 'obj-$(CONFIG_KSU) += kernelsu/' "$MAKEFILE"; then
  printf '\nobj-$(CONFIG_KSU) += kernelsu/\n' >> "$MAKEFILE"
fi

if ! grep -Fq 'source "drivers/kernelsu/Kconfig"' "$KCONFIG"; then
  if ! grep -q '^endmenu$' "$KCONFIG"; then
    echo "ERROR: no endmenu in drivers/Kconfig; refusing an unsafe edit." >&2
    exit 7
  fi
  sed -i '/^endmenu/i source "drivers/kernelsu/Kconfig"' "$KCONFIG"
fi

echo "KSUN source pinned and linked at $ACTUAL"
echo "Review: git -C KernelSU-Next status --short"
echo "Next: merge config fragment, run olddefconfig, then inspect .config."
echo "This script does not build, package, boot, or flash a kernel."
 Makefile; then
  echo "ERROR: expected Linux 5.10.275 source tree." >&2
  exit 9
fi

if [ -d "common/drivers" ]; then
  DRIVER_DIR="$(pwd)/common/drivers"
elif [ -d "drivers" ]; then
  DRIVER_DIR="$(pwd)/drivers"
else
  echo "ERROR: run this script from the kernel source root (drivers/ not found)." >&2
  exit 2
fi

MAKEFILE="$DRIVER_DIR/Makefile"
KCONFIG="$DRIVER_DIR/Kconfig"

if [ -e "$DRIVER_DIR/kernelsu" ] && [ ! -L "$DRIVER_DIR/kernelsu" ]; then
  echo "ERROR: $DRIVER_DIR/kernelsu already exists and is not a symlink; refusing to overwrite." >&2
  exit 3
fi

if [ ! -d "$KSUN_DIR/.git" ]; then
  if [ -e "$KSUN_DIR" ]; then
    echo "ERROR: $KSUN_DIR exists but is not a Git checkout." >&2
    exit 4
  fi
  git clone --no-checkout https://github.com/KernelSU-Next/KernelSU-Next.git "$KSUN_DIR"
fi

REMOTE="$(git -C "$KSUN_DIR" remote get-url origin)"
case "$REMOTE" in
  https://github.com/KernelSU-Next/KernelSU-Next.git|https://github.com/KernelSU-Next/KernelSU-Next)
    ;;
  *)
    echo "ERROR: unexpected KernelSU-Next origin: $REMOTE" >&2
    exit 5
    ;;
esac

git -C "$KSUN_DIR" fetch --depth 1 origin "$KSUN_REV"
git -C "$KSUN_DIR" checkout --detach FETCH_HEAD
ACTUAL="$(git -C "$KSUN_DIR" rev-parse HEAD)"
if [ "$ACTUAL" != "$KSUN_REV" ]; then
  echo "ERROR: KSUN revision mismatch: expected $KSUN_REV, got $ACTUAL" >&2
  exit 6
fi

RELATIVE_KSU="$(realpath --relative-to="$DRIVER_DIR" "$KSUN_DIR/kernel")"
if [ ! -L "$DRIVER_DIR/kernelsu" ]; then
  ln -s "$RELATIVE_KSU" "$DRIVER_DIR/kernelsu"
fi

if ! grep -Fq 'obj-$(CONFIG_KSU) += kernelsu/' "$MAKEFILE"; then
  printf '\nobj-$(CONFIG_KSU) += kernelsu/\n' >> "$MAKEFILE"
fi

if ! grep -Fq 'source "drivers/kernelsu/Kconfig"' "$KCONFIG"; then
  if ! grep -q '^endmenu$' "$KCONFIG"; then
    echo "ERROR: no endmenu in drivers/Kconfig; refusing an unsafe edit." >&2
    exit 7
  fi
  sed -i '/^endmenu/i source "drivers/kernelsu/Kconfig"' "$KCONFIG"
fi

echo "KSUN source pinned and linked at $ACTUAL"
echo "Review: git -C KernelSU-Next status --short"
echo "Next: merge config fragment, run olddefconfig, then inspect .config."
echo "This script does not build, package, boot, or flash a kernel."
