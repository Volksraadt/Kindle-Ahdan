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
| Tidak ada CI | `.github/workflows/kernel.yml` (kernel, ~5 menit) dan `rom.yml` (ROM penuh, bisa dilanjut lewat ccache) di GitHub Actions |
| Tool boot.img lama cuma biner i386 dan unpacker-nya crash | `tools/sprdboot.py` (Python murni). Diuji: bongkar lalu pasang lagi boot.img/recovery.img stock hasilnya identik byte-per-byte |

## Apa yang sudah diverifikasi

- **Kernel berhasil dibangun** dengan skrip di repo ini (Ubuntu 24.04, toolchain LineageOS
  `arm-linux-androideabi-4.9`, ~2,5 menit). `dt.img` hasil build **identik byte-per-byte** dengan
  `dt.img` bawaan device tree jedld, tanda konfigurasi dan toolchain sudah benar.
  Hasilnya ada di `prebuilt-kernel/` (zImage, dt.img, sprdwl.ko, SHA256SUMS).
- **Lingkungan Docker diuji**: image `docker/Dockerfile` berhasil dibangun dan kernel berhasil dikompilasi di dalamnya.
- **Manifest dicek**: 279 repo GitHub di manifest semuanya masih ada, kecuali `hardware_sprd`
  (sudah diganti). Repo AOSP dari googlesource tidak bisa dicek dari lingkungan saya.
- **Pipeline build ROM disimulasikan**: `build_rom.sh` dijalankan dengan `brunch` tiruan. Rebuild
  kernel, pemasangan modul, perakitan boot.img, dan paket Odin semuanya jalan.
- **Belum diverifikasi**: build ROM penuh (butuh ~150 GB disk + beberapa jam) dan uji boot di tablet
  asli. Lihat [docs/STATUS.md](docs/STATUS.md).

## Siap pakai sekarang (tanpa build)

Di folder `smt285-release/` di Project Files:

- `kernel-test/SMT285-OS-kernel-test-stock5.1.1-AQH1.tar.md5`: kernel SMT285-OS dibungkus dengan
  ramdisk Android 5.1.1 stock. Flash lewat Odin (slot AP) untuk **menguji kernelnya di tablet kamu
  tanpa mengganti Android**. Kalau boot normal, kernelnya aman dipakai untuk ROM.
- `stock-rescue/T285XXU0AQH1-stock-boot-recovery.tar.md5`: boot + recovery **stock asli** AQH1
  (dari dump firmware publik). Flash ini kalau kernel test bikin bootloop.

Lihat [docs/FLASHING.md](docs/FLASHING.md) bagian "Tes kernel dulu".

## Build ROM di GitHub (tanpa PC kuat)

1. Push repo ini ke GitHub sebagai repo **publik** (menit Actions gratis tak terbatas).
2. Tab **Actions** > *Build ROM SM-T285* > **Run workflow**.
3. Build pertama di runner 4 core kemungkinan lebih dari 6 jam. Workflow otomatis berhenti rapi di
   menit ke-300 dan menyimpan ccache. Klik **Re-run all jobs**, run berikutnya melanjutkan lebih cepat.
4. Hasil (paket Odin + zip TWRP) muncul di bagian *Artifacts* run yang sukses.

Workflow ini belum pernah dijalankan (belum ada repo GitHub-nya), jadi run pertama mungkin perlu
dibetulin sedikit. Kirim log-nya (artifact `build-log`) kalau gagal.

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
