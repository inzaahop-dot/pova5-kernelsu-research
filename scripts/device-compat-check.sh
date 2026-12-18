#!/system/bin/sh
# Read-only device preflight for the TECNO LH7n / Chihiro KSUN research.
# This script NEVER writes partitions, changes boot state, loads modules, or installs anything.

fail=0
check() {
  label="$1"; actual="$2"; expected="$3"
  if [ "$actual" = "$expected" ]; then
    printf '[PASS] %s: %s\n' "$label" "$actual"
  else
    printf '[FAIL] %s: got "%s", expected "%s"\n' "$label" "$actual" "$expected"
    fail=1
  fi
}
info() { printf '[INFO] %s\n' "$*"; }

device="$(getprop ro.product.device 2>/dev/null)"
model="$(getprop ro.product.model 2>/dev/null)"
board="$(getprop ro.board.platform 2>/dev/null)"
abi="$(getprop ro.product.cpu.abi 2>/dev/null)"
sdk="$(getprop ro.build.version.sdk 2>/dev/null)"
release="$(uname -r 2>/dev/null)"

printf '%s\n' '=== LH7n read-only compatibility preflight ==='
check 'Android device codename' "$device" 'TECNO-LH7n'
check 'SoC platform' "$board" 'mt6789'
check 'Primary ABI' "$abi" 'arm64-v8a'
check 'Android API level' "$sdk" '34'

case "$model" in
  *TECNO*POVA*5*|*LH7n*) printf '[PASS] Model: %s\n' "$model" ;;
  *) printf '[WARN] Model string is unusual: "%s" (confirm it is TECNO POVA 5 / LH7n)\n' "$model" ;;
esac

printf '[INFO] Running kernel release: %s\n' "$release"
case "$release" in
  5.10.209-android12-9-*) printf '%s\n' '[PASS] Runtime kernel matches the recorded V782 stock release family.' ;;
  5.10.257*) printf '%s\n' '[WARN] Runtime kernel is in the Chihiro 5.10.257 family; this is not the recorded stock V782 kernel.' ;;
  *) printf '%s\n' '[FAIL] Kernel release is not a recognized, validated target. Compatibility is unverified.'; fail=1 ;;
esac

info 'This check validates device identity and a known kernel-release family only.'
info 'It does NOT prove KSUN/module ABI compatibility. Exact Image.gz provenance, full imported-symbol CRCs, config and vendor-module matching are separate mandatory gates.'
info 'No install, module load, boot-image patch, or partition write was attempted.'

if [ "$fail" -eq 0 ]; then
  printf '%s\n' '[RESULT] DEVICE PREFLIGHT PASSED; kernel/module compatibility is still NOT APPROVED.'
  exit 0
else
  printf '%s\n' '[RESULT] PREFLIGHT FAILED OR UNRECOGNIZED; STOP. Do not install or flash.'
  exit 2
fi
