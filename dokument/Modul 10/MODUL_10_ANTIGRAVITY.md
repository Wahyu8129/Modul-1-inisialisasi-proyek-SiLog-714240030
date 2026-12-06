# Modul 10 SiLog: Panduan Kerja untuk Antigravity

Pemanfaatan Fitur Perangkat (kamera, pindai kode, lokasi, peta) pada proyek `silog_app` yang **sudah ada**.

---

## Cara pakai (untuk praktikan)

1. Buka folder `silog_app` di Antigravity.
2. Salin file ini ke `docs/MODUL_10_ANTIGRAVITY.md`.
3. Salin PDF modul ke `docs/modul-10.pdf`. File ini wajib, karena kode dasar 10.3, 10.4, dan 10.5 diambil dari sana.
4. Kirim prompt ini ke agent:

> Baca `docs/MODUL_10_ANTIGRAVITY.md` dan `docs/modul-10.pdf`. Kerjakan Tahap 0 saja, laporkan hasilnya, lalu tunggu persetujuan saya.

5. Setelah tiap tahap, periksa hasilnya, lalu kirim: `Lanjutkan Tahap N`.

Jika agent tidak bisa membaca PDF, lampirkan PDF di chat atau tempel Kode Program 10.3–10.5 sebagai teks.

---

## Aturan untuk agent

- Ini proyek lanjutan. **Jangan** menjalankan `flutter create` dan jangan menimpa file yang sudah ada tanpa membacanya dulu.
- Ikuti struktur, penamaan, state management, dan penyimpanan data yang sudah dipakai proyek.
- Nama folder dan class di panduan ini adalah acuan. Sesuaikan dengan isi proyek.
- Jika modul stok, "gudang aktif", status pengiriman, atau layar detail pengiriman tidak ditemukan, **berhenti dan tanyakan**. Jangan membuat versi tiruan diam-diam.
- Setiap akhir tahap: jalankan `flutter analyze`, perbaiki error, jelaskan perubahan secara singkat, lalu commit.
- Jangan `git push` tanpa persetujuan.
- Jangan mengarang hasil uji, koordinat, nilai ketelitian, atau tangkapan layar.

---

## Tahap 0: Periksa proyek (belum mengubah apa pun)

1. Jalankan `flutter --version`, `git status`, `git branch`.
2. Baca `pubspec.yaml`, seluruh isi `lib/`, dan `android/app/src/main/AndroidManifest.xml`.
3. Laporkan:
   - Struktur folder (`lib/tampilan`, `lib/data`, dan lainnya).
   - State management dan cara penyimpanan data.
   - Model barang/stok, cara menambah stok, dan cara menentukan gudang aktif.
   - Model pengiriman, daftar status, dan tempat status diubah.
   - Layar daftar (punya AppBar) dan layar detail pengiriman.
   - Apakah barang berkode `B-1024` sudah ada.
4. Pastikan Flutter minimal 3.29 (syarat versi baru `mobile_scanner` dan `geolocator`). Jika lebih lama, beri tahu praktikan sebelum lanjut.
5. Tuliskan rencana file yang akan dibuat atau diubah.

---

## Tahap 1: Cabang, dependensi, izin

1. Jika ada perubahan yang belum di-commit, tanyakan dulu. Lalu dari cabang pekerjaan terakhir:
   ```bash
   git checkout -b praktikum/modul-10
   git branch
   ```
2. Tambahkan library:
   ```bash
   flutter pub add mobile_scanner geolocator flutter_map latlong2 image_picker
   flutter pub get
   ```
3. Di `AndroidManifest.xml`, di dalam `<manifest>` dan sebelum `<application>` (jangan duplikat):
   ```xml
   <uses-permission android:name="android.permission.CAMERA" />
   <uses-permission android:name="android.permission.INTERNET" />
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
   ```
4. Jika build Android meminta `minSdk` atau versi Gradle/Kotlin lebih tinggi, ubah sesuai pesan error dan catat untuk jurnal.

Commit: `modul-10: tambah dependensi dan izin perangkat`

---

## Tahap 2: Layar pemindaian (`lib/tampilan/pindai_page.dart`)

Dasar: **Kode Program 10.3**, dengan penyesuaian berikut.

1. `errorBuilder` pada `mobile_scanner` versi 7 hanya menerima dua argumen. Kode di modul (tiga argumen) akan error:
   ```dart
   errorBuilder: (context, error) => ...
   ```
2. Penanganan izin ditolak, di dalam `errorBuilder`:
   - Jika `error.errorCode == MobileScannerErrorCode.permissionDenied`, tampilkan pesan yang jelas.
   - Tombol **Coba lagi** untuk memulai ulang kamera.
   - Di Android, tombol **Buka Pengaturan** memakai `Geolocator.openAppSettings()`.
   - Di web (`kIsWeb`), jangan panggil fungsi itu. Tampilkan petunjuk: klik ikon di address bar, izinkan kamera, muat ulang.
3. Sembunyikan tombol senter di web.
4. Bungkus `Scaffold` dengan `PopScope` agar tombol kembali juga mengembalikan `_hasilPindai`, sama seperti tombol **Selesai**. Pastikan tidak terjadi `pop` ganda.
5. Pertahankan debounce 800 ms dan pencegahan kode ganda.

Commit: `modul-10: layar pemindaian kode barang`

---

## Tahap 3: Integrasi pindai dengan stok (Tugas 1)

1. Tambahkan tombol pindai di AppBar layar daftar. Buka `PindaiPage` dan tunggu hasilnya (`List<String>`).
2. Urai isi kode. Contoh `B-1024;Sepatu Lari Pria`:
   ```dart
   final bagian = nilai.split(';');
   final kodeBarang = bagian.first.trim();
   ```
3. Untuk tiap kode, tambah **1 unit** stok barang itu pada **gudang aktif**, memakai fungsi stok yang sudah ada, lalu simpan.
4. Kode yang tidak terdaftar: tampilkan pesan, jangan buat barang otomatis.
5. Setelah selesai, tampilkan ringkasan (berhasil / tidak dikenal) dan perbarui daftar.
6. Jika `B-1024` belum ada, tambahkan sebagai data contoh dengan cara yang sesuai proyek.

Aturan hitung: satu kode dihitung sekali per sesi pindai. Untuk menambah unit kedua, buka layar pindai lagi.

Commit: `modul-10: integrasi hasil pindai dengan stok`

---

## Tahap 4: Layanan lokasi (`lib/data/layanan_lokasi.dart`)

Dasar: **Kode Program 10.4**, dengan penyesuaian berikut.

1. `desiredAccuracy` sudah usang. Ganti dengan:
   ```dart
   return Geolocator.getCurrentPosition(
     locationSettings: const LocationSettings(
       accuracy: LocationAccuracy.high,
       timeLimit: Duration(seconds: 30),
     ),
   );
   ```
2. Beri `LokasiDitolak` penanda jenis kegagalan (layanan mati, ditolak sementara, ditolak permanen) agar UI bisa menampilkan tombol yang tepat.

Commit: `modul-10: layanan pembacaan lokasi`

---

## Tahap 5: Peta armada (`lib/tampilan/peta_armada_page.dart`)

Dasar: **Kode Program 10.5**, ditambah:

1. Tombol sesuai jenis kegagalan:
   - Ditolak sementara: **Minta izin lagi**.
   - Ditolak permanen (Android): `Geolocator.openAppSettings()`.
   - Layanan mati (Android): `Geolocator.openLocationSettings()`.
   - Web: tampilkan petunjuk mengubah izin lewat address bar.
2. Indikator loading saat membaca lokasi, dan cek `if (!mounted) return;` setelah `await`.
3. Peringatan jika ketelitian lebih dari 100 meter (ambang pilihan, bisa diubah).
4. Tambahkan tombol peta di AppBar layar daftar. Modul meminta tombol ini tetapi tidak memberi kodenya.
5. Tetap tampilkan atribusi OpenStreetMap.

Commit: `modul-10: peta posisi armada`

---

## Tahap 6: Koordinat saat status Diterima (Tugas 2)

1. Tambahkan field nullable pada model pengiriman: `latTerima`, `lonTerima`, `ketelitianTerima`, `waktuTerima`.
2. Perbarui serialisasi atau skema database. Data lama tanpa field ini harus tetap bisa dibuka.
3. Saat status diubah menjadi **Diterima**, baca lokasi lewat `LayananLokasi`, lalu simpan.
4. Jika lokasi gagal, tampilkan pilihan: **Coba lagi**, **Simpan tanpa koordinat**, atau **Batal**.
5. Tampilkan semua titik serah terima pada peta dengan marker berbeda. Saat marker ditekan, tampilkan nomor pengiriman, waktu, dan ketelitian.

Commit: `modul-10: catat koordinat serah terima`

---

## Tahap 7: Foto bukti serah terima (Tugas 3)

1. Di layar detail pengiriman, tambahkan tombol **Ambil Foto Bukti**:
   ```dart
   final XFile? foto = await ImagePicker().pickImage(
     source: ImageSource.camera,
     maxWidth: 1280,
     imageQuality: 70,
   );
   if (foto == null) return;
   final bytes = await foto.readAsBytes();
   ```
2. Preview memakai `Image.memory(bytes)` agar jalan di web dan Android. Jangan pakai `Image.file`.
3. Tangkap `PlatformException` (misalnya izin kamera ditolak) dan tampilkan pesan tanpa crash.
4. Simpan foto per pengiriman mengikuti penyimpanan proyek. Jika proyek hanya memakai penyimpanan kecil seperti `shared_preferences`, tanyakan dulu sebelum menyimpan data gambar.

Catatan: di browser desktop, `ImageSource.camera` biasanya membuka pemilih file, bukan webcam. Uji kamera sebenarnya di ponsel.

Commit: `modul-10: foto bukti serah terima`

---

## Tahap 8: Pengujian (dilakukan praktikan)

```bash
flutter analyze
flutter run -d chrome --web-port=5000
```

Port tetap membuat izin dan data lokal tidak berubah antar percobaan.

| No | Uji | Hasil yang diharapkan | Screenshot |
|----|-----|-----------------------|------------|
| 1 | Pindai QR berisi `B-1024;Sepatu Lari Pria` | Kode masuk daftar | [ ] |
| 2 | Tekan Selesai | Stok `B-1024` di gudang aktif +1 | [ ] |
| 3 | Tolak izin kamera, muat ulang | Pesan jelas, tidak crash | [ ] |
| 4 | Baca Posisi Saya | Koordinat dan ketelitian tampil | [ ] |
| 5 | Lihat peta | Marker gudang, armada, dan garis tampil | [ ] |
| 6 | Tolak izin lokasi | Pesan jelas, tidak crash | [ ] |
| 7 | Ubah status ke Diterima | Titik serah terima tampil di peta | [ ] |
| 8 | Ambil foto bukti | Preview tampil di detail | [ ] |
| 9 | Ulangi di ponsel/emulator Android | Bandingkan ketelitian | [ ] |

- QR dibuat di https://www.qr-code-generator.com, lalu tampilkan di layar ponsel ke kamera laptop.
- Emulator: set kamera ke webcam di pengaturan AVD. Lokasi emulator adalah simulasi, jadi untuk membandingkan ketelitian pakai **ponsel asli** jika ada.

---

## Tahap 9: Draf jurnal

Agent membuat `docs/JURNAL_MODUL_10.md`. Bagian hasil uji diberi tanda `[ISI SENDIRI]`.

1. Identitas: nama, NIM, kelas, nomor dan judul modul, tanggal praktikum.
2. Tujuan praktikum.
3. Alat dan bahan beserta versi (ambil dari `flutter --version` dan `pubspec.lock`).
4. Langkah kerja dan screenshot tiap tahap penting.
5. Kode program dan penjelasan singkat.
6. Hasil eksekusi, analisis, error, dan penyelesaiannya.
7. Jawaban Tugas 1–4.
8. Kesimpulan dan kendala.
9. Tautan repositori dan screenshot riwayat commit.

### Tabel perbandingan (Tugas 4)

Kolom "Hasil uji" diisi dari percobaan sendiri.

| Fitur | Library | Dukungan browser | Dukungan Android | Hasil uji browser | Hasil uji Android |
|-------|---------|------------------|------------------|-------------------|-------------------|
| Pindai kode | mobile_scanner | Ya, lewat izin kamera browser | Ya | [ISI] | [ISI] |
| Foto | image_picker | Terbatas: desktop membuka pemilih file | Ya, kamera dan galeri | [ISI] | [ISI] |
| Lokasi | geolocator | Ya, umumnya kurang teliti | Ya, GPS | [ISI m] | [ISI m] |
| Peta | flutter_map | Ya | Ya | [ISI] | [ISI] |

### Checklist pengumpulan

- [ ] `pindai_page.dart`, `layanan_lokasi.dart`, `peta_armada_page.dart`
- [ ] Screenshot kode terbaca beserta daftar hasil pindai
- [ ] Screenshot koordinat beserta ketelitian (meter)
- [ ] Screenshot posisi armada dan gudang di peta
- [ ] Screenshot saat izin kamera atau lokasi ditolak
- [ ] Tabel perbandingan browser dan Android
- [ ] Setiap screenshot menampilkan jendela browser/emulator utuh, kode program, nama, dan NIM
- [ ] PDF bernama `NIM_Nama_Modul-10.pdf` beserta tautan repo cabang `praktikum/modul-10`
- [ ] Diunggah ke LMS ULBI paling lambat 5×24 jam setelah sesi praktikum
