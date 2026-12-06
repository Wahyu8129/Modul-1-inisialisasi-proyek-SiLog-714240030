# JURNAL PRAKTIKUM PEMROGRAMAN IV
## MODUL 10: PEMANFAATAN FITUR PERANGKAT

---

### 1. Identitas Praktikan
* **Nama:** Wahyu Andika T
* **NIM:** 714240030
* **Program Studi / Kelas:** D4 Teknik Informatika — `[ISI SENDIRI: Kelas]`
* **Mata Kuliah:** Pemrograman IV
* **Nomor & Judul Modul:** Modul 10 — Pemanfaatan Fitur Perangkat
* **Tanggal Praktikum:** `[ISI SENDIRI: Tanggal Praktikum]`
* **Cabang GitHub:** `praktikum/modul-10`

---

### 2. Tujuan Praktikum
1. Memanfaatkan kamera perangkat menggunakan `mobile_scanner` untuk pemindaian kode barang (QR Code / Barcode) pada proses bongkar muat logistik SiLog dan mengintegrasikannya dengan penambahan stok gudang aktif.
2. Mengelola izin akses kamera dan lokasi secara aman untuk kondisi diberikan, ditolak sementara, dan ditolak permanen tanpa menyebabkan aplikasi berhenti paksa (*crash*), termasuk penyesuaian perilaku pada target *browser* dan Android.
3. Membaca koordinat lokasi terkini beserta tingkat ketelitian (meter) menggunakan `geolocator`, serta mencatat koordinat saat status pengiriman diubah menjadi **Diterima**.
4. Menyajikan posisi gudang acuan, posisi armada, jalur perjalanan (*polyline*), dan titik serah terima barang pada peta digital OpenStreetMap menggunakan `flutter_map` dan `latlong2`.
5. Mengambil dan menyimpan foto bukti serah terima pengiriman menggunakan `image_picker` dan menampilkannya sebagai *preview* pada layar detail pengiriman.

---

### 3. Alat dan Bahan (Beserta Versi)
Berdasarkan keluaran `flutter --version` dan berkas `pubspec.lock`:

| Komponen / Library | Versi | Kegunaan |
|---|---|---|
| Flutter SDK | `3.47.4` (channel `stable`) | Framework pengembangan aplikasi multi-platform |
| Dart SDK | `3.13.3` | Bahasa pemrograman utama |
| DevTools | `2.60.0` | Alat inspeksi dan debugging Flutter |
| `mobile_scanner` | `7.5.0` | Pemindaian QR Code / Barcode via kamera |
| `geolocator` | `14.1.2` | Pembacaan koordinat GPS / jaringan & jarak meter |
| `flutter_map` | `8.4.0` | Penyajian peta digital OpenStreetMap |
| `latlong2` | `0.10.1` | Representasi koordinat `LatLng` untuk peta |
| `image_picker` | `1.2.4` | Pengambilan foto bukti serah terima dari kamera |
| `sembast` / `sembast_web` | `3.10.1` / `2.4.7` | Penyimpanan lokal NoSQL (`silog.db`) |
| `shared_preferences` | `2.5.6` | Penyimpanan preferensi gudang aktif (`GD-BDG`, dll.) |
| Browser & Perangkat Uji | Chrome (`--web-port=5000`) & `[ISI SENDIRI: Tipe HP/Emulator Android]` | Pengujian target web dan Android |

---

### 4. Langkah Kerja dan Tangkapan Layar

1. **Penyiapan Cabang & Dependensi (Tahap 1):**
   * Membuat cabang kerja baru `praktikum/modul-10` dari `praktikum/modul-09`.
   * Menambahkan library `mobile_scanner`, `geolocator`, `flutter_map`, `latlong2`, dan `image_picker`.
   * Menambahkan deklarasi izin `CAMERA`, `INTERNET`, `ACCESS_FINE_LOCATION`, dan `ACCESS_COARSE_LOCATION` pada `android/app/src/main/AndroidManifest.xml`.
2. **Pembuatan Layar Pemindaian (`lib/tampilan/pindai_page.dart`) & Integrasi Stok (Tahap 2 & 3):**
   * Membangun `PindaiPage` dengan `MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates)`, *debounce* 800 ms, penanganan `errorBuilder` 2 argumen, kontrol `PopScope`, tombol pindai di AppBar `DaftarPengirimanPage` dan `StokPage`, serta integrasi ke `StokRepository` (`+1` unit pada gudang aktif).
   * Memastikan barang contoh `B-1024` (*Sepatu Lari Pria*) tersedia di `GD-BDG`.
   * **Screenshot `SS-01` — Kode Terbaca & Daftar Hasil Pindai:** `[ISI SENDIRI: Lampirkan SS-01_pindai_qr_b1024.png (jendela browser/emulator utuh beserta kode program, nama, dan NIM)]`
   * **Screenshot `SS-02` — Stok Bertambah di Gudang Aktif:** `[ISI SENDIRI: Lampirkan SS-02_ringkasan_stok_bertambah.png (dialog ringkasan / Stok Gudang GD-BDG menampilkan B-1024 bertambah +1)]`
3. **Layanan Lokasi (`lib/data/layanan_lokasi.dart`) & Peta Armada (`lib/tampilan/peta_armada_page.dart`) (Tahap 4 & 5):**
   * Menerapkan `LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 30))` dan enum `JenisGagalLokasi`.
   * Menampilkan marker Gudang Utama Bandung (`-6.8842, 107.5731`), marker posisi armada, *polyline*, jarak dalam km, peringatan jika ketelitian > 100 meter, dan atribusi OpenStreetMap.
   * **Screenshot `SS-04` — Koordinat & Ketelitian (Meter):** `[ISI SENDIRI: Lampirkan SS-04_koordinat_ketelitian_browser.png]`
   * **Screenshot `SS-05` — Posisi Armada dan Gudang di Peta Digital:** `[ISI SENDIRI: Lampirkan SS-05_peta_armada_gudang.png]`
4. **Penanganan Penolakan Izin Kamera / Lokasi:**
   * Menghapus izin kamera/lokasi melalui ikon pengatur izin pada *address bar* browser, lalu memuat ulang halaman.
   * **Screenshot `SS-03` — Izin Kamera Ditolak (Tanpa Crash):** `[ISI SENDIRI: Lampirkan SS-03_izin_kamera_ditolak.png]`
   * **Screenshot `SS-06` — Izin Lokasi Ditolak (Tanpa Crash):** `[ISI SENDIRI: Lampirkan SS-06_izin_lokasi_ditolak.png]`
5. **Koordinat Serah Terima & Foto Bukti (`lib/model/pengiriman.dart`, `lib/tampilan/detail_pengiriman_page.dart`) (Tahap 6 & 7):**
   * Menambahkan field `latTerima`, `lonTerima`, `ketelitianTerima`, `waktuTerima`, dan `fotoBuktiBase64` pada `Pengiriman` beserta `PengirimanRepository` di `silog.db`.
   * **Screenshot `SS-07a` & `SS-07b` — Status Diterima & Marker Titik Serah Terima di Peta:** `[ISI SENDIRI: Lampirkan SS-07a_detail_status_diterima.png dan SS-07b_marker_serah_terima_peta.png]`
   * **Screenshot `SS-08` — Preview Foto Bukti Serah Terima:** `[ISI SENDIRI: Lampirkan SS-08_foto_bukti_serah_terima.png]`
   * **Screenshot `SS-09` — Uji Banding Lokasi di Android:** `[ISI SENDIRI: Lampirkan SS-09_uji_android_lokasi_ketelitian.png]`

---

### 5. Kode Program Utama dan Penjelasan Singkat

* **`lib/tampilan/pindai_page.dart`**: Mengelola kamera lewat `MobileScannerController`, meredam deteksi berulang dengan jeda 800 ms, menangani penolakan izin di `errorBuilder` (menampilkan tombol *Coba lagi*, serta *Buka Pengaturan* khusus non-web dan petunjuk *address bar* khusus web), dan mengembalikan `List<String>` baik via tombol **Selesai** maupun tombol kembali (`PopScope`).
* **`lib/tampilan/pindai_stok_helper.dart` & `lib/data/stok_repository.dart`**: Mengurai hasil pindai berformat `kode;nama`, membaca gudang aktif dari `Preferensi().ambilGudangTerakhir()`, menambah stok sebanyak 1 unit per kode unik dalam satu sesi pindai, dan melaporkan kode tidak dikenal tanpa membuatnya otomatis.
* **`lib/data/layanan_lokasi.dart`**: Memeriksa status layanan lokasi dan izin (`denied`, `deniedForever`), melempar `LokasiDitolak` dengan `JenisGagalLokasi`, serta memanggil `Geolocator.getCurrentPosition` dengan `LocationSettings`.
* **`lib/tampilan/peta_armada_page.dart`**: Menampilkan peta OpenStreetMap dengan `TileLayer`, marker Gudang Utama Bandung, marker posisi armada, `PolylineLayer`, marker hijau titik serah terima (`latTerima`, `lonTerima`) yang dapat diketuk untuk melihat nomor resi, waktu, dan ketelitian, serta peringatan otomatis bila ketelitian > 100 meter.
* **`lib/model/pengiriman.dart`, `lib/data/pengiriman_repository.dart`, `lib/tampilan/detail_pengiriman_page.dart`**: Mencatat koordinat dan waktu saat status diubah ke **Diterima** (dengan dialog *Coba lagi* / *Simpan tanpa koordinat* / *Batal* bila lokasi gagal), serta mengambil foto bukti menggunakan `ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1280, imageQuality: 70)` dengan preview `Image.memory` dan penyimpanan persisten di Sembast (`silog.db`).

---

### 6. Hasil Eksekusi, Analisis, Error, dan Penyelesaiannya

#### Hasil Pengujian Otomatis (`flutter analyze` & `flutter test`)
* `flutter analyze`: **0 issues found**.
* `flutter test`: **23 test cases passed** (`order_test.dart`, `stok_test.dart`, `widget_test.dart`, dan `modul10_test.dart`).

#### Hasil Uji Langsung pada Browser & Android

| No | Skenario Uji | Target Hasil yang Diharapkan | Hasil Uji Praktikan |
| :---: | :--- | :--- | :--- |
| 1 | Pindai QR `B-1024;Sepatu Lari Pria` | Kode terbaca & masuk daftar pindai | `[ISI SENDIRI]` |
| 2 | Tekan **Selesai** | Stok `B-1024` di gudang aktif bertambah +1 unit | `[ISI SENDIRI]` |
| 3 | Tolak izin kamera lalu muat ulang | Pesan error jelas, tombol Coba lagi tampil, tidak crash | `[ISI SENDIRI]` |
| 4 | Tekan **Baca Posisi Saya** | Koordinat dan ketelitian (meter) tampil | `[ISI SENDIRI]` |
| 5 | Lihat peta armada | Marker gudang, armada, dan garis polyline tampil | `[ISI SENDIRI]` |
| 6 | Tolak izin lokasi | Pesan error sesuai jenis kegagalan, tidak crash | `[ISI SENDIRI]` |
| 7 | Ubah status ke **Diterima** | Koordinat tercatat & titik serah terima tampil di peta | `[ISI SENDIRI]` |
| 8 | Tekan **Ambil Foto Bukti** | Preview foto tampil via `Image.memory` di detail | `[ISI SENDIRI]` |
| 9 | Ulangi pembacaan lokasi di HP/Emulator Android | Bandingkan ketelitian (meter) dengan browser | `[ISI SENDIRI]` |

#### Error yang Ditemui dan Penyelesaiannya
1. **Perubahan API `mobile_scanner` 7.5.0 (`errorBuilder`):**
   * *Masalah:* Pada kode dasar modul, `errorBuilder` ditulis menggunakan 3 argumen `(context, error, child)`, sedangkan `mobile_scanner` versi `7.5.0` hanya menerima 2 argumen `(context, error)`.
   * *Penyelesaian:* Menyesuaikan tanda tangan fungsi menjadi `Widget _bangunTampilanError(BuildContext context, MobileScannerException error)`.
2. **Parameter `desiredAccuracy` usang pada `geolocator` 14.1.2:**
   * *Masalah:* Parameter `desiredAccuracy` pada `Geolocator.getCurrentPosition` telah deprecated.
   * *Penyelesaian:* Menggantinya dengan `locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 30))`.
3. **Widget `RichAttributionWidget` usang pada `flutter_map` 8.4.0:**
   * *Masalah:* `flutter analyze` melaporkan peringatan deprecated pada `RichAttributionWidget` dan `TextSourceAttribution`.
   * *Penyelesaian:* Menggunakan `SimpleAttributionLayer.singleLink(text: '© OpenStreetMap contributors')` dari API v2 `flutter_map`.

---

### 7. Jawaban Tugas Praktikum (Tugas 1–4)

1. **Tugas 1 (Integrasi Pemindaian dengan Modul Stok):**
   * Tombol pindai ditambahkan di AppBar `DaftarPengirimanPage` dan `StokPage`.
   * Hasil pindai dari `PindaiPage` diurai menggunakan `nilai.split(';').first.trim()`, lalu dicocokkan terhadap stok pada gudang aktif (`Preferensi().ambilGudangTerakhir()`) melalui `StokRepository.prosesHasilPindai`. Setiap kode unik dalam satu sesi menambah `+1` unit pada stok yang terdaftar, sedangkan kode yang tidak terdaftar dilaporkan di dialog ringkasan tanpa dibuat otomatis.
2. **Tugas 2 (Pencatatan Koordinat saat Status Diterima & Penanda di Peta):**
   * Model `Pengiriman` diperluas dengan field nullable `latTerima`, `lonTerima`, `ketelitianTerima`, dan `waktuTerima`, serta serialisasi backward-compatible pada `toMap`/`fromMap`.
   * Saat tombol **Tandai Diterima** ditekan pada `DetailPengirimanPage`, aplikasi memanggil `LayananLokasi().posisiSekarang()`. Jika gagal, pengguna diberi pilihan **Coba lagi**, **Simpan tanpa koordinat**, atau **Batal**. Semua pengiriman dengan koordinat terima ditampilkan sebagai marker hijau (`Icons.where_to_vote`) di `PetaArmadaPage` dan memunculkan dialog informasi resi, waktu, dan ketelitian saat diketuk.
3. **Tugas 3 (Pengambilan Foto Bukti Serah Terima):**
   * `DetailPengirimanPage` dilengkapi tombol **Ambil Foto Bukti** yang memanggil `ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1280, imageQuality: 70)`.
   * Foto dibaca menjadi `Uint8List`, ditampilkan dengan `Image.memory`, ditangani `PlatformException`-nya bila izin ditolak, dan disimpan secara persisten di database Sembast (`silog.db`, store `'pengiriman'`) dalam bentuk Base64.
4. **Tugas 4 (Tabel Perbandingan Dukungan Fitur Perangkat: Browser vs Android):**

| Fitur | Library | Dukungan browser | Dukungan Android | Hasil uji browser | Hasil uji Android |
|---|---|---|---|---|---|
| Pindai kode | `mobile_scanner` | Ya, lewat izin kamera browser | Ya | `[ISI SENDIRI]` | `[ISI SENDIRI]` |
| Foto | `image_picker` | Terbatas: desktop membuka pemilih file | Ya, kamera dan galeri | `[ISI SENDIRI]` | `[ISI SENDIRI]` |
| Lokasi | `geolocator` | Ya, umumnya kurang teliti (berbasis jaringan/IP/Wi-Fi) | Ya, GPS | `[ISI SENDIRI m]` | `[ISI SENDIRI m]` |
| Peta | `flutter_map` | Ya | Ya | `[ISI SENDIRI]` | `[ISI SENDIRI]` |

---

### 8. Kesimpulan dan Kendala
* **Kesimpulan:** Seluruh fitur perangkat keras (pemindai QR/Barcode, lokasi GPS/jaringan, peta interaktif OpenStreetMap, dan kamera dokumentasi) berhasil diintegrasikan ke dalam aplikasi `silog_app` dengan penanganan izin yang aman untuk platform web maupun Android.
* **Kendala:** `[ISI SENDIRI: Tuliskan kendala nyata selama pengujian di Chrome/Android, misalnya ketelitian lokasi browser berbasis jaringan atau pemilih file di desktop]`

---

### 9. Tautan Repositori dan Riwayat Commit
* **Tautan Repositori (Cabang Modul 10):** `https://github.com/Wahyu8129/Modul-1-inisialisasi-proyek-SiLog-714240030/tree/praktikum/modul-10`
* **Screenshot Riwayat Commit (`SS-10`):** `[ISI SENDIRI: Lampirkan SS-10_riwayat_commit_github.png setelah push ke GitHub]`
