# Panduan pasang SMT285-OS di SM-T285

> **Risiko.** Pasang custom ROM membuat garansi Knox hangus (permanen) dan bisa membuat tablet
> bootloop. Samsung punya *Download Mode* di bootloader, jadi hampir semua kasus bootloop masih
> bisa dipulihkan dengan flash firmware stock lewat Odin. Yang **tidak bisa** dipulihkan tanpa
> backup adalah partisi **EFS** (IMEI, sinyal LTE). Backup EFS itu wajib.

## 0. Cek dulu

- Model harus **SM-T285** (Pengaturan > Tentang perangkat). SM-T280 (Wi-Fi saja, `gtexswifi`)
  **tidak cocok**. Varian SM-T285M kabarnya juga jalan, tapi belum saya verifikasi.
- Baterai minimal 60%.
- Backup semua data (foto, chat, dll). Semua data akan terhapus.
- PC Windows untuk Odin (atau Linux/macOS pakai Heimdall).
- Kabel USB data yang bagus, colok langsung ke port PC (bukan hub).

## 1. Siapkan file

| File | Sumber |
|---|---|
| Odin 3.13/3.14 + driver USB Samsung | situs driver resmi Samsung / Odin dari XDA |
| Firmware stock **T285XXU0AQH1** (Android 5.1.1) untuk region kamu | Bifrost / Frija / SamFirm (download langsung dari server Samsung), atau sfirmware.com |
| TWRP atau SHRP untuk `gtexslte` (.tar) | thread XDA SM-T285 (tidak ada TWRP resmi di twrp.me) |
| ROM SMT285-OS (`.tar.md5` untuk Odin, atau `.zip` untuk TWRP) | hasil build repo ini |

ROM ini dibuat di atas bootloader/modem stock AQH1, jadi samakan dulu firmware-nya.

**Tablet kamu masih Android 5.1.1? Itu normal.** Samsung tidak pernah merilis update di atas
Android 5.1.1 untuk SM-T285, dan firmware dasar yang dibutuhkan (AQH1) juga Android 5.1.1.
Cek *Pengaturan > Tentang perangkat > Nomor versi*:

- Berakhiran `AQH1`: langsung lompat ke langkah 3.
- Kode lain (misalnya `AQH3`, `AQB1`, dll.): flash AQH1 di langkah 2. Selama angka setelah `XXU`
  sama-sama `0` (`T285XXU0...`), versi bootloader-nya sama, jadi Odin tidak akan menolak.
  Kalau Odin gagal dengan `SW REV CHECK FAIL`, pakai firmware stock terbaru yang bootloader-nya
  sama dengan milikmu, jangan memaksakan AQH1.

## 2. Flash firmware stock AQH1 (kalau firmware kamu beda)

1. Matikan tablet. Masuk **Download Mode**: tahan **Volume Bawah + Home + Power**, lalu tekan
   Volume Atas untuk lanjut.
2. Buka Odin, colok USB, pastikan kotak ID:COM jadi biru.
3. Masukkan file firmware ke BL / AP / CP / CSC sesuai namanya. Klik **Start**. Tunggu *PASS*.
4. Biarkan boot sekali ke Android stock.

## 3. Pasang TWRP/SHRP

1. Di Android stock: Pengaturan > Tentang > ketuk *Nomor versi* 7x, lalu di *Opsi pengembang*
   aktifkan **OEM unlock** kalau opsinya ada.
2. Masuk Download Mode lagi. Di Odin: tab *Options*, **matikan Auto Reboot**.
3. File recovery `.tar` masuk ke slot **AP**, klik **Start**, tunggu *PASS*.
4. Cabut USB. Tahan **Volume Bawah + Home + Power** sampai layar mati, lalu **langsung** pindah ke
   **Volume Atas + Home + Power** sampai logo TWRP muncul. Kalau terlanjur boot ke Android,
   recovery stock akan menimpa TWRP dan langkah 2-4 harus diulang.

## 3b. (Disarankan) Tes kernel dulu di Android 5.1.1 stock

Sebelum menghabiskan waktu build/flash ROM, cek dulu apakah kernel SMT285-OS boot di tablet kamu.

1. Pastikan firmware kamu **AQH1** (paket test ini pakai ramdisk AQH1).
2. Download Mode, Odin: `SMT285-OS-kernel-test-stock5.1.1-AQH1.tar.md5` di slot **AP**, Start.
3. Tablet harus boot ke Android 5.1.1 seperti biasa. Akan muncul tulisan kecil merah
   "KERNEL IS NOT SEANDROID ENFORCING" di logo awal. Itu normal untuk kernel custom.
4. Cek: Pengaturan > Tentang > *Versi kernel* harus `3.10.107-...`. Tes Wi-Fi, layar, suara.
5. Kalau macet di logo lebih dari 5 menit: masuk Download Mode lagi, flash
   `T285XXU0AQH1-stock-boot-recovery.tar.md5`, dan tablet kembali seperti semula.
   (Paket rescue ini juga mengembalikan recovery stock, jadi TWRP perlu di-flash ulang.)

Kabari hasilnya. Boot normal artinya separuh risiko ROM sudah terlewati.

## 4. Backup (jangan dilewati)

Di TWRP: *Backup* > centang **EFS** (wajib), plus Boot, System, Data kalau mau bisa balik ke stock
dengan cepat. Salin folder `TWRP/BACKUPS` ke PC.

## 5. Pasang ROM

**Cara A, lewat TWRP (pakai .zip):**
1. *Wipe* > *Advanced Wipe*: centang Dalvik/ART Cache, System, Data, Cache. Geser.
2. Salin zip ROM ke tablet (MTP atau `adb push`), lalu *Install* > pilih zip > geser.
3. Opsional: GApps **ARM, 7.1, pico** (penyimpanan cuma 8 GB, RAM 1,5 GB, jadi pakai yang paling kecil).
4. *Reboot System*. Boot pertama bisa 5-15 menit.

**Cara B, lewat Odin (pakai .tar.md5):**
1. Download Mode, file `SMT285-OS-...tar.md5` masuk slot **AP**, Start.
2. Setelah PASS, masuk recovery dan lakukan *Wipe > Factory reset*, lalu reboot.

## 6. Kalau bootloop

- Masih bisa masuk Download Mode (Vol Bawah + Home + Power), jadi tenang.
- Mau bantu debug: build ulang dengan `INSECURE_ADB=1`, lalu `adb logcat` saat boot.
- Balik ke stock: flash firmware AQH1 lewat Odin seperti langkah 2. Kalau sinyal/IMEI hilang,
  restore EFS dari backup TWRP.

## Pengguna Linux (Heimdall)

```bash
tar -xf SMT285-OS-*.tar.md5           # dapat boot.img dan system.img
heimdall flash --BOOT boot.img --SYSTEM system.img
```
Nama partisi bisa berbeda; cek dulu dengan `heimdall print-pit`.
