#!/bin/bash
# Build kernel 3.10 SM-T285 secara terpisah: zImage + dt.img + modul wifi (sprdwl.ko).
# Bisa dipakai di dalam pohon LineageOS (default) atau berdiri sendiri:
#   KERNEL_DIR=/path/kernel CROSS_COMPILE=/path/arm-linux-androideabi- ./build_kernel.sh
# Sudah diuji: berhasil di Ubuntu 24.04 (GCC host 13) dengan toolchain
# LineageOS arm-linux-androideabi-4.9, ~2,5 menit di 4 core.
set -euo pipefail
SRC=${SRC:-/src}
HERE=$(cd "$(dirname "$0")/.." && pwd)
KERNEL_DIR=${KERNEL_DIR:-$SRC/kernel/samsung/gtexslte}
CROSS_COMPILE=${CROSS_COMPILE:-$SRC/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9/bin/arm-linux-androideabi-}
OUT=${OUT:-$KERNEL_DIR/out-smt285}
JOBS=${JOBS:-$(nproc)}
export ARCH=arm CROSS_COMPILE

cd "$KERNEL_DIR"

# Patch dtc agar bisa dikompilasi GCC host >= 10 (error "multiple definition of yylloc").
for p in "$HERE"/patches/kernel/*.patch; do
  if git apply --check "$p" 2>/dev/null; then git apply "$p" && echo "[kernel] patch: $(basename "$p")"; fi
done

make mrproper
make gtexslte_defconfig
make -j"$JOBS" zImage
make -j"$JOBS" modules
make dtbs

# dtbTool bawaan kernel adalah biner i386 (butuh libc6:i386 + libstdc++6:i386 di host 64-bit).
./scripts/dtbTool -o dt.img "$KERNEL_DIR/arch/arm/boot/dts/" -p "$KERNEL_DIR/scripts/dtc/"
make -C external_module/wifi KDIR="$KERNEL_DIR"

mkdir -p "$OUT/modules"
cp -f arch/arm/boot/zImage dt.img "$OUT/"
find drivers external_module -name '*.ko' -exec cp -f {} "$OUT/modules/" \;
# Bersihkan pohon kernel lagi supaya `brunch` (yang build dengan O=KERNEL_OBJ) tidak menolak.
make -C external_module/wifi KDIR="$KERNEL_DIR" clean >/dev/null 2>&1 || true
make mrproper >/dev/null
echo "[kernel] hasil di $OUT"; ls -la "$OUT" "$OUT/modules"
