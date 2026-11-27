# SMT285-OS

Custom ROM untuk **Samsung Galaxy Tab A 7.0 (2016) LTE, SM-T285** (codename `gtexslte`),
berbasis **LineageOS 14.1 (Android 7.1.2)**.

Repo ini bukan ROM yang ditulis dari nol (itu butuh tahunan kerja untuk chip Spreadtrum yang
sudah ditinggal vendornya). Isinya adalah resep build yang **sudah diperbaiki supaya bisa jalan lagi
di 2026**, di atas kerja komunitas jedld / lineage-gtexslte:

| Masalah di source asli | Perbaikan di repo ini |
|---|---|
| `jedld/hardware_sprd` sudah dihapus dari GitHub, jadi `repo sync` gagal total | `local_manifests/smt285.xml` menggantinya dengan fork `linux-t285/hardware_sprd`, dipin ke commit era cm-14.1 |
| Kernel 3.10 gagal compile di distro modern (`multiple definition of yylloc`) | `patches/kernel/0001-dtc-...patch` |
| Lingkungan build Nougat (JDK 8, python2, Jack TLS) susah disiapkan | `docker/Dockerfile` (Ubuntu 20.04) |
| Langkah build manual dan tersebar | `scripts/docker_run.sh all` satu perintah: sync, build ROM, rebuild kernel, rakit boot.img, paket Odin |
| Tidak ada CI | `.github/workflows/kernel.yml` membangun kernel otomatis di GitHub Actions |

## Apa yang sudah diverifikasi

- **Kernel berhasil dibangun** dengan skrip di repo ini (Ubuntu 24.04, toolchain LineageOS
  `arm-linux-androideabi-4.9`, ~2,5 menit). `dt.img` hasil build **identik byte-per-byte** dengan
  `dt.img` bawaan device tree jedld, tanda konfigurasi dan toolchain sudah benar.
  Hasilnya ada di `prebuilt-kernel/` (zImage, dt.img, sprdwl.ko, SHA256SUMS).
- **Lingkungan Docker diuji**: image `docker/Dockerfile` berhasil dibangun dan kernel berhasil dikompilasi di dalamnya.
- **Manifest dicek**: 279 repo GitHub di manifest semuanya masih ada, kecuali `hardware_sprd`
  (sudah diganti). Repo AOSP dari googlesource tidak bisa dicek dari lingkungan saya.
- **Belum diverifikasi**: build ROM penuh (butuh ~150 GB disk + beberapa jam) dan uji boot di tablet
  asli. Lihat [docs/STATUS.md](docs/STATUS.md).

## Cara build (PC Linux / WSL2, butuh Docker)

Kebutuhan: disk kosong **150 GB+** (SSD sangat disarankan), RAM 16 GB (atau 8 GB + swap 16 GB),
internet stabil (download ~60-80 GB).

```bash
git clone <repo ini> smt285-os && cd smt285-os
WORK=/mnt/disk-besar/smt285 bash scripts/docker_run.sh all
```

Hasil ada di `$WORK/out/target/product/gtexslte/`:

- `SMT285-OS-lineage-14.1-<tanggal>-UNOFFICIAL-gtexslte.tar.md5` untuk **Odin** (boot + system [+ recovery])
- `lineage-14.1-*.zip` (kalau terbentuk) untuk **TWRP**

Mode lain: `sync` (download saja), `rom` (build saja), `kernel` (kernel saja), `shell` (masuk container).
Opsi: `INSECURE_ADB=1` supaya ADB aktif sejak boot pertama (untuk ambil log kalau bootloop).

Kernel saja, tanpa Docker:

```bash
git clone --depth 1 -b performance_2 https://github.com/jedld/kernel_samsung_gtexslte kernel
git clone --depth 1 -b cm-14.1 https://github.com/LineageOS/android_prebuilts_gcc_linux-x86_arm_arm-linux-androideabi-4.9 tc
sudo dpkg --add-architecture i386 && sudo apt install bc lzop libssl-dev libc6:i386 libstdc++6:i386
KERNEL_DIR=$PWD/kernel CROSS_COMPILE=$PWD/tc/bin/arm-linux-androideabi- OUT=$PWD/out bash scripts/build_kernel.sh
```

## Cara pasang

Baca **[docs/FLASHING.md](docs/FLASHING.md)** sampai habis sebelum mulai. Singkatnya:
firmware stock `T285XXU0AQH1` → TWRP/SHRP via Odin → **backup EFS** → wipe → flash ROM.

## Kredit

jedld (Joseph Emmanuel Dayo) dan tim lineage-gtexslte (device tree, vendor, kernel, port framework),
mdries14887 (build guide Docker), Bardia Moshiri / linux-t285 (fork hardware_sprd), ngoquang2708 &
Remilia Scarlet (hardware sc8830), steadfasterX (/e/ OS port), SHRP-Devices (recovery tree).
