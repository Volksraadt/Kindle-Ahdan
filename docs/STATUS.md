# Status, keterbatasan, dan kenapa pilihannya LineageOS 14.1

## Spesifikasi perangkat

Spreadtrum SC9830 (sc8830), 4x Cortex-A7 1,5 GHz (32-bit), Mali-400 MP2, RAM 1,5 GB,
eMMC 8 GB, layar 1280x800, kernel vendor Linux 3.10, firmware terakhir Android 5.1.1.

## Fitur (dari laporan XDA, /e/ OS, dan catatan commit jedld; belum saya uji di tablet)

| Fitur | Status |
|---|---|
| Boot, layar, sentuh, Wi-Fi | Jalan |
| Telepon/SMS/data LTE (RIL) | Belum ada laporan jelas (ada RIL OSS + blob stock di source) |
| Audio | Jalan |
| Kamera foto | Jalan |
| **Rekam video** | **Rusak** (hardware encoder Spreadtrum tidak jalan) |
| Bluetooth | Jalan tapi kadang crash |
| GPS | Belum ada laporan jelas |
| SELinux | Permissive (dibutuhkan blob Bluetooth) |
| Status keseluruhan | **Alpha**. Cocok untuk tablet kedua, baca/browsing ringan, navigasi |

## Apa yang sudah dan belum diverifikasi

- ✅ Kernel dibangun sukses dengan skrip repo ini; `dt.img` identik dengan milik device tree.
- ✅ Semua 279 repo GitHub di manifest masih ada (cek 27 Nov 2026), satu yang hilang sudah diganti.
- ⚠️ `hardware/sprd` pengganti dipin ke commit `a8d70ce` (Juli 2017). Device tree jedld terakhir
  diubah Okt 2017, jadi mungkin ada beberapa perbaikan gralloc/audio bulan Sep-Nov 2017 di
  `hardware_sprd` asli yang hilang. Kalau build gagal di `hardware/sprd`, coba alternatif yang ada
  di komentar `local_manifests/smt285.xml` (`ngoquang2708/android_hardware_sprd`, cm-14.1).
- ✅ `tools/sprdboot.py` diuji: boot.img dan recovery.img stock AQH1 dibongkar lalu dipasang lagi,
  hasilnya identik byte-per-byte (termasuk hash header dan tanda SEANDROID).
- ✅ Paket kernel test (kernel SMT285-OS + ramdisk stock 5.1.1) dirakit dan diverifikasi isinya.
  `mali.ko` stock dibuang dari ramdisk karena GPU Mali sudah built-in di kernel ini.
- ✅ `build_rom.sh` disimulasikan end-to-end dengan `brunch` tiruan (2 bug ketemu dan dibetulkan).
- ❌ Build ROM penuh belum dicoba: lingkungan cloud saya cuma punya 60 GB disk dan tidak bisa
  mengakses `android.googlesource.com` (mirror AOSP di GitHub cuma punya sebagian kecil repo).
  Jalannya sekarang: workflow `rom.yml` di GitHub Actions (runner GitHub bisa akses server Google,
  disk dikosongkan dulu + out/ di /mnt), atau PC/VPS sendiri (150 GB+).
- ❌ Belum diuji di tablet asli.

## Kenapa bug rekam video dan Bluetooth belum saya patch

Dua-duanya ada di blob tertutup Spreadtrum (encoder video hardware, stack BT). Mematikan encoder
hardware sudah dilakukan jedld (commit "hw encoders are broken"). Memperbaikinya butuh tes langsung
di tablet sambil baca logcat, jadi patch tebakan tanpa perangkat lebih berisiko daripada membantu.
Setelah ROM boot di tablet kamu, kirim `adb logcat` saat rekam video/BT crash dan itu bisa digarap.

## Opsi lain yang saya pertimbangkan

| Opsi | Kenapa tidak dipilih |
|---|---|
| Android 9-14 / GSI | SM-T285 tidak mendukung Project Treble, CPU 32-bit, kernel 3.10, RAM 1,5 GB. Tidak ada port yang jalan. |
| postmarketOS (Linux mainline/downstream) | Port saudara SM-T280 (MR !4979, 2024) cuma sampai layar splash lalu ditinggal. SC9830 tidak didukung kernel mainline. |
| Droidian / Halium (Linux mobile) | Org `linux-t285` mulai 2022-2023 tapi tidak selesai. |
| Tulis OS dari nol | Tanpa datasheet dan driver open-source Spreadtrum, layar/Wi-Fi/modem tidak akan jalan. |
| **LineageOS 14.1** | **Satu-satunya basis yang pernah boot dengan hampir semua hardware jalan.** |

## Alternatif siap pakai (tanpa build)

- **/e/ OS Nougat unofficial** oleh steadfasterX (Nov 2020), basis LineageOS 14.1, butuh firmware
  AQH1. Thread XDA: "[ROM][e-OS] Samsung Galaxy Tab A 7.0 LTE".
- **LineageOS 14.1 + TWRP** re-host: `github.com/PedroDev1-ux/GAPPS-TWRP-AND-LINEAGE-OS-14.1-...-SM-T285M-GTEXSLTE`.

Kedua sumber itu pihak ketiga, jadi periksa dulu sebelum dipasang.

## Sumber

- Device tree: https://github.com/jedld/device_samsung_gtexslte (cm-14.1)
- Manifest: https://github.com/jedld/android (cm-14.1)
- Kernel: https://github.com/jedld/kernel_samsung_gtexslte (performance_2)
- Build guide Docker: https://github.com/mdries14887/Lineage-gtexslte-build_guide
- hardware_sprd pengganti: https://github.com/linux-t285/hardware_sprd
- Recovery tree: https://github.com/SHRP-Devices/device_samsung_gtexslte
- /e/ OS: https://community.e.foundation/t/unofficial-build-n-samsung-galaxy-tab-a-7-0-lte-sm-t285-gtexslte/23352
- postmarketOS SM-T280: https://gitlab.com/postmarketOS/pmaports/-/merge_requests/4979
