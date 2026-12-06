# Panduan Praktikum & Daftar Screenshot Wajib — Modul 10 (SiLog)

**Nama:** Wahyu Andika T  
**NIM:** 714240030  
**Cabang Git:** `praktikum/modul-10`  
**File Jurnal:** [JURNAL_MODUL_10.md](JURNAL_MODUL_10.md)

---

## A. Persiapan Sebelum Mulai Praktikum

1. Pastikan cabang Git aktif adalah `praktikum/modul-10`:
   ```bash
   git branch
   ```
2. Pastikan kamera laptop/webcam aktif, dan siapkan HP untuk:
   * Menampilkan QR Code dari situs `https://www.qr-code-generator.com`
   * (Opsional/Tugas 4) Menguji target Android (HP Android via USB debugging atau Emulator Android).
3. Jalankan aplikasi di **Google Chrome** dengan port tetap `5000` (agar izin kamera & lokasi konsisten):
   ```bash
   flutter run -d chrome --web-port=5000
   ```

---

## B. Aturan Wajib Pengambilan Screenshot (Sesuai Halaman 10–11 PDF Modul 10)

Agar tidak terkena pengurangan nilai saat dinilai oleh dosen pengampu, perhatikan aturan berikut pada **setiap screenshot**:
1. **Tampilkan jendela browser/emulator secara utuh** (terlihat *address bar* `localhost:5000/...` dan tampilan aplikasi lengkap).
2. **Sertakan kode program yang relevan** (misalnya letakkan VS Code dan Chrome berdampingan *split-screen*, atau lampirkan screenshot kode di bagian Kode Program).
3. **Cantumkan Nama dan NIM (`Wahyu Andika T — 714240030`)** secara jelas pada dokumen jurnal atau *caption* setiap gambar.
4. Simpan hasil tangkapan layar ke folder `dokument/Modul 10/screenshots/` (opsional agar rapi) sebelum disusun ke PDF bernama **`714240030_Wahyu_Andika_T_Modul-10.pdf`**.

---

## C. Langkah Praktikum & Daftar Screenshot yang Harus Diambil

### 1. Uji Pemindaian Kode Barang (`SS-01` & `SS-02`)
1. Buka situs `https://www.qr-code-generator.com` di layar HP Anda, pilih **TEXT**, lalu ketik persis:
   ```text
   B-1024;Sepatu Lari Pria
   ```
2. Di aplikasi SiLog (Chrome), lihat AppBar halaman **Daftar Pengiriman**, lalu klik ikon **QR Scanner** (`Pindai Kode Barang`).
3. Saat Chrome memunculkan dialog izin kamera di kiri atas, klik **Allow / Izinkan**.
4. Arahkan QR Code di layar HP ke webcam laptop hingga muncul SnackBar `Kode terbaca: B-1024;Sepatu Lari Pria` dan item masuk daftar *Barang terpindai: 1*.
   * 📸 **Ambil `SS-01_pindai_qr_b1024.png`**: Menunjukkan kamera aktif, kode `B-1024;Sepatu Lari Pria` terbaca, dan muncul di daftar hasil pemindaian.
5. Tekan tombol hijau **Selesai** di pojok kanan bawah.
6. Muncul dialog **Ringkasan Pemindaian (GD-BDG)** yang menampilkan `B-1024 (Sepatu Lari Pria) → 11 unit` (bertambah `+1` dari stok awal `10`).
   * 📸 **Ambil `SS-02_ringkasan_stok_bertambah.png`**: Menunjukkan dialog ringkasan hasil pindai (atau buka menu **Stok Gudang** untuk menunjukkan stok `B-1024` di `GD-BDG` kini menjadi `11 unit`).
7. *(Opsional untuk analisis)* Coba pindai QR kode acak misalnya `X-9999;Barang Uji` untuk melihat bahwa kode tersebut masuk daftar **Kode tidak dikenal** dan tidak dibuat otomatis.

---

### 2. Uji Penolakan Izin Kamera (`SS-03`)
1. Masih di halaman Chrome (`http://localhost:5000`), klik ikon **pengatur situs / gembok** di sebelah kiri *address bar*.
2. Pada bagian **Camera (Kamera)**, ubah izin menjadi **Block (Blokir)**.
3. Tekan **`F5`** untuk memuat ulang halaman Chrome.
4. Klik lagi ikon **QR Scanner** di AppBar.
5. Pastikan aplikasi **tidak berhenti paksa (*crash*)** dan menampilkan pesan error izin ditolak beserta petunjuk *address bar* dan tombol **Coba lagi**.
   * 📸 **Ambil `SS-03_izin_kamera_ditolak.png`**: Memperlihatkan pesan penolakan izin kamera tanpa crash pada jendela browser utuh.
6. *Jangan lupa kembalikan izin Kamera ke **Allow** setelah screenshot diambil.*

---

### 3. Uji Layanan Lokasi & Peta Armada (`SS-04` & `SS-05`)
1. Kembali ke halaman **Daftar Pengiriman**, klik ikon **Peta** (`Posisi Armada`) pada AppBar.
2. Tekan tombol biru **Baca Posisi Saya** di bagian bawah layar.
3. Klik **Allow / Izinkan** saat Chrome meminta izin lokasi.
4. Tunggu beberapa detik hingga muncul koordinat, nilai ketelitian (dalam **meter**), jarak dari gudang (**km**), marker cokelat Gudang Utama Bandung, marker biru armada, dan garis jalur biru (*polyline*). *(Jika ketelitian > 100 meter, banner peringatan kuning juga akan tampil).*
   * 📸 **Ambil `SS-04_koordinat_ketelitian_browser.png`**: Fokus memperlihatkan angka **Koordinat**, **Ketelitian (... meter)**, dan **Jarak dari gudang (... km)**. *(Catat nilai ketelitian meternya untuk Tugas 4!)*
   * 📸 **Ambil `SS-05_peta_armada_gudang.png`**: Memperlihatkan marker Gudang Utama Bandung, marker posisi armada, garis polyline, dan atribusi `© OpenStreetMap contributors` di peta.
   *(Catatan: Jika semua elemen pada `SS-04` dan `SS-05` sudah terlihat jelas dalam satu layar utuh, Anda boleh memakai dua tangkapan layar terpisah atau menyorot masing-masing bagian).*

---

### 4. Uji Penolakan Izin Lokasi (`SS-06`)
1. Klik ikon **pengatur situs / gembok** di *address bar* Chrome.
2. Ubah izin **Location (Lokasi)** menjadi **Block (Blokir)**, lalu tekan **`F5`**.
3. Buka kembali layar **Posisi Armada**, lalu tekan tombol **Baca Posisi Saya**.
4. Pastikan aplikasi menampilkan kotak pesan error merah beserta petunjuk *address bar* dan tombol **Minta izin lagi** tanpa crash.
   * 📸 **Ambil `SS-06_izin_lokasi_ditolak.png`**: Memperlihatkan perilaku aplikasi ketika izin lokasi ditolak.
5. *Kembalikan izin Lokasi ke **Allow** setelah screenshot selesai.*

---

### 5. Uji Koordinat Serah Terima Status `Diterima` — Tugas 2 (`SS-07`)
1. Dari **Daftar Pengiriman**, klik salah satu resi yang belum diterima, misalnya **`SLG-2026-0001`** (status *Dalam Perjalanan*).
2. Di halaman Detail Pengiriman, tekan tombol **Tandai Diterima**.
3. Tunggu pembacaan lokasi selesai hingga status berubah menjadi **Diterima** dan muncul bagian **Data Serah Terima** (Waktu Diterima, Koordinat, Ketelitian).
   * 📸 **Ambil `SS-07a_detail_status_diterima.png`**: Memperlihatkan status berubah menjadi `Diterima` dan koordinat tercatat di detail pengiriman.
4. Kembali ke Daftar Pengiriman, buka **Posisi Armada**, lalu **ketuk marker hijau** (`where_to_vote`) di peta.
   * 📸 **Ambil `SS-07b_marker_serah_terima_peta.png`**: Memperlihatkan dialog **Titik Serah Terima SLG-2026-0001** (nomor resi, waktu diterima, dan ketelitian).

---

### 6. Uji Foto Bukti Serah Terima — Tugas 3 (`SS-08`)
1. Buka kembali detail pengiriman **`SLG-2026-0001`** (atau resi lainnya).
2. Gulir ke bagian **Bukti Serah Terima**, tekan tombol **Ambil Foto Bukti**.
3. Pada browser desktop akan terbuka pemilih berkas (*file picker*)—pilih salah satu foto/gambar barang `.jpg`/`.png` dari komputer Anda. *(Pada HP Android langsung membuka kamera).*
4. Pastikan *preview* foto langsung tampil di bawah judul **Bukti Serah Terima**.
   * 📸 **Ambil `SS-08_foto_bukti_serah_terima.png`**: Memperlihatkan preview foto bukti serah terima pada layar Detail Pengiriman.

---

### 7. Uji Banding di Emulator / Ponsel Android — Tugas 4 (`SS-09`)
1. Hubungkan ponsel Android (USB Debugging) atau jalankan Emulator Android, lalu jalankan:
   ```bash
   flutter run
   ```
2. Buka **Posisi Armada** -> tekan **Baca Posisi Saya** -> izinkan lokasi GPS -> catat angka **Ketelitian (meter)** pada Android.
3. Coba juga **Pindai Kode Barang** dan **Ambil Foto Bukti** di Android untuk mengisi kolom *Hasil uji Android* pada Tabel Tugas 4 di [JURNAL_MODUL_10.md](JURNAL_MODUL_10.md).
   * 📸 **Ambil `SS-09_uji_android_lokasi_ketelitian.png`**: Memperlihatkan aplikasi berjalan di HP/Emulator Android lengkap dengan koordinat dan nilai ketelitian GPS.

---

### 8. Upload ke GitHub & Screenshot Riwayat Commit (`SS-10`)
1. Commit dokumen tambahan jika diinginkan (misal folder `dokument/Modul 10/`):
   ```bash
   git add "dokument/Modul 10/"
   git commit -m "modul-10: lengkapi panduan dan dokumen modul 10"
   ```
2. Upload cabang `praktikum/modul-10` ke GitHub Anda:
   ```bash
   git push -u origin praktikum/modul-10
   ```
3. Buka `https://github.com/Wahyu8129/Modul-1-inisialisasi-proyek-SiLog-714240030/commits/praktikum/modul-10` di browser.
   * 📸 **Ambil `SS-10_riwayat_commit_github.png`**: Memperlihatkan seluruh riwayat commit pada cabang `praktikum/modul-10` di GitHub.

---

## D. Checklist Akhir Sebelum Export PDF & Upload LMS ULBI

- [ ] Seluruh nilai `[ISI SENDIRI]` di [JURNAL_MODUL_10.md](JURNAL_MODUL_10.md) sudah diisi sesuai hasil pengamatan Anda.
- [ ] Ke-10 screenshot (`SS-01` s.d. `SS-10`) sudah ditempelkan ke jurnal.
- [ ] Tabel perbandingan Browser vs Android (Tugas 4) terisi lengkap dengan nilai ketelitian meter masing-masing platform.
- [ ] Kode berkas wajib (`pindai_page.dart`, `layanan_lokasi.dart`, `peta_armada_page.dart`) ikut tercantum dan sudah ter-push di cabang `praktikum/modul-10`.
- [ ] Export jurnal menjadi PDF bernama **`714240030_Wahyu_Andika_T_Modul-10.pdf`**.
- [ ] Unggah PDF + tautan repositori cabang `praktikum/modul-10` ke **LMS ULBI** maksimal **5×24 jam** setelah sesi praktikum.
