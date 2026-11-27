#!/bin/bash
# Langkah 2: build ROM LineageOS 14.1 lengkap untuk SM-T285, lalu rakit boot.img
# dengan kernel yang dibangun ulang, dan bungkus jadi paket Odin (.tar.md5).
#
# Butuh: ~150 GB disk kosong, RAM 16 GB (atau 8 GB + swap 16 GB), 3-8 jam build pertama.
set -o pipefail
SRC=${SRC:-/src}
HERE=$(cd "$(dirname "$0")/.." && pwd)
DATE=$(date +%Y%m%d)
OUTD=${OUT_DIR:-$SRC/out}
PRODUCT=$OUTD/target/product/gtexslte
cd "$SRC"

[ -n "${USE_CCACHE:-}" ] && command -v ccache >/dev/null && ccache -M 50G >/dev/null || true

# Patch kernel dulu, karena brunch juga ikut mengompilasi kernel in-tree.
for p in "$HERE"/patches/kernel/*.patch; do
  (cd kernel/samsung/gtexslte && git apply --check "$p" 2>/dev/null && git apply "$p" && echo "[rom] patch kernel: $(basename "$p")") || true
done

# envsetup.sh/brunch LineageOS tidak aman dengan `set -u`, jadi dimatikan sampai brunch selesai.
set +u
source build/envsetup.sh
# Catatan: brunch kadang gagal di tahap paket recovery (OSError Errno 2 di
# add_img_to_target_files). Itu bug lama yang diketahui; system.img sudah jadi
# di titik itu, jadi kita lanjut selama system.img ada.
brunch gtexslte || echo "[rom] brunch selesai dengan error, cek apakah system.img terbentuk..."
[ -f "$PRODUCT/system.img" ] || { echo "[rom] GAGAL: system.img tidak ada. Lihat log di atas."; exit 1; }

set -eu  # mulai sini, error apa pun langsung menghentikan build

# Kernel in-tree dari brunch belum tentu boot; bangun ulang secara terpisah (rekomendasi jedld).
SRC=$SRC OUT=$PRODUCT/kernel-smt285 bash "$HERE/scripts/build_kernel.sh"
mkdir -p "$PRODUCT/root/lib/modules"
cp -f "$PRODUCT"/kernel-smt285/modules/*.ko "$PRODUCT/root/lib/modules/"

# Opsional: ADB langsung aktif tanpa otorisasi sejak boot pertama (berguna untuk debug).
if [ "${INSECURE_ADB:-0}" = "1" ]; then
  sed -i 's/^ro.adb.secure=1/ro.adb.secure=0/; s/^ro.secure=1/ro.secure=0/' "$PRODUCT/root/default.prop"
fi

MKBOOTFS=$OUTD/host/linux-x86/bin/mkbootfs
MINIGZIP=$OUTD/host/linux-x86/bin/minigzip
DEGAS=$OUTD/host/linux-x86/bin/degas-mkbootimg
if [ -x "$MKBOOTFS" ] && [ -x "$MINIGZIP" ]; then
  "$MKBOOTFS" "$PRODUCT/root" | "$MINIGZIP" > "$PRODUCT/ramdisk-smt285.gz"
else
  (cd "$PRODUCT/root" && find . | LC_ALL=C sort | cpio -o -H newc -R 0:0 --quiet | gzip -9n) > "$PRODUCT/ramdisk-smt285.gz"
fi
if [ -x "$DEGAS" ]; then
  "$DEGAS" -o "$PRODUCT/boot.img" --base 0 --pagesize 2048 \
    --kernel "$PRODUCT/kernel-smt285/zImage" --cmdline "console=ttyS1,115200n8" \
    --ramdisk "$PRODUCT/ramdisk-smt285.gz" --dt "$PRODUCT/kernel-smt285/dt.img" \
    --signature "$SRC/device/samsung/gtexslte/seandroid.img"
else
  python3 "$HERE/tools/sprdboot.py" create "$PRODUCT/boot.img" "$PRODUCT/kernel-smt285/zImage" \
    "$PRODUCT/ramdisk-smt285.gz" "$PRODUCT/kernel-smt285/dt.img" "$SRC/device/samsung/gtexslte/seandroid.img"
fi
python3 "$HERE/tools/sprdboot.py" info "$PRODUCT/boot.img"

NAME=SMT285-OS-lineage-14.1-$DATE-UNOFFICIAL-gtexslte
cd "$PRODUCT"
rm -f "$NAME".tar "$NAME".tar.md5
FILES="boot.img system.img"
[ -f recovery.img ] && FILES="$FILES recovery.img"
tar -H ustar -c $FILES > "$NAME.tar"
md5sum -t "$NAME.tar" >> "$NAME.tar"
mv "$NAME.tar" "$NAME.tar.md5"
sha256sum "$NAME.tar.md5" boot.img system.img > "$NAME.sha256"
ls -la $FILES lineage-14.1-*.zip 2>/dev/null || true
echo
echo "[rom] SELESAI. Paket Odin: $PRODUCT/$NAME.tar.md5 (isi: $FILES)"
echo "[rom] Kalau ada lineage-14.1-*.zip di folder yang sama, itu versi untuk TWRP."
