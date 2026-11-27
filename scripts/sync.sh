#!/bin/bash
# Langkah 1: download source LineageOS 14.1 + device tree SM-T285 (~60-80 GB).
set -euo pipefail
SRC=${SRC:-/src}
JOBS=${JOBS:-$(nproc)}
HERE=$(cd "$(dirname "$0")/.." && pwd)

mkdir -p "$SRC" && cd "$SRC"
if [ ! -d .repo ]; then
  # Lewati prebuilt macOS/MIPS yang tidak dipakai, hemat beberapa GB.
  python3 "$(command -v repo)" init -u https://github.com/jedld/android.git -b cm-14.1 --depth=1 \
    -g "${REPO_GROUPS:-default,-darwin,-mips,-notdefault}"
fi
mkdir -p .repo/local_manifests
cp -f "$HERE"/local_manifests/*.xml .repo/local_manifests/

# Diulang otomatis karena repo sync sering putus di koneksi lambat.
for i in 1 2 3 4 5; do
  if python3 "$(command -v repo)" sync -c -j"$JOBS" --force-sync --no-tags --no-clone-bundle; then
    echo "[sync] selesai"; exit 0
  fi
  echo "[sync] gagal (percobaan $i), ulang lagi dalam 30 detik..."; sleep 30
done
echo "[sync] gagal 5x, cek koneksi lalu jalankan ulang skrip ini"; exit 1
