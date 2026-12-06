import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide Finder;
import 'package:geolocator/geolocator.dart';
import 'package:project_1/data/layanan_lokasi.dart';
import 'package:project_1/data/pengiriman_repository.dart';
import 'package:project_1/data/preferensi.dart';
import 'package:project_1/data/stok_repository.dart';
import 'package:project_1/model/barang.dart';
import 'package:project_1/model/gudang.dart';
import 'package:project_1/model/pengiriman.dart';
import 'package:project_1/tampilan/detail_pengiriman_page.dart';
import 'package:project_1/tampilan/peta_armada_page.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LokasiGagalPalsu extends LayananLokasi {
  @override
  Future<Position> posisiSekarang() async {
    throw LokasiDitolak(
      'Izin lokasi ditolak untuk pengujian.',
      jenis: JenisGagalLokasi.ditolakSementara,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Pengujian Model & Repository Pengiriman (Modul 10 Tugas 2 & 3)', () {
    test('fromMap mendukung data lama tanpa field koordinat atau foto', () {
      final mapLama = <String, Object?>{
        'resi': 'SLG-2026-0001',
        'asal': {
          'kode': 'GD-BDG',
          'nama': 'Gudang Utama Bandung',
          'kota': 'Bandung',
        },
        'kotaTujuan': 'Surabaya',
        'barang': {
          'kode': 'B-1024',
          'nama': 'Sepatu Lari Pria',
          'hargaSatuan': 450000,
          'beratKg': 1.2,
        },
        'jumlah': 10,
        'tanggalKirim': DateTime(2026, 9, 8).toIso8601String(),
        'status': 'Dalam Perjalanan',
      };

      final p = Pengiriman.fromMap(mapLama);
      expect(p.resi, 'SLG-2026-0001');
      expect(p.latTerima, isNull);
      expect(p.lonTerima, isNull);
      expect(p.ketelitianTerima, isNull);
      expect(p.waktuTerima, isNull);
      expect(p.fotoBuktiBytes, isNull);
    });

    test('toMap & fromMap menyimpan koordinat serah terima dan foto bukti', () {
      final waktu = DateTime(2026, 12, 2, 9, 30);
      final p = Pengiriman(
        resi: 'SLG-2026-0009',
        asal: Gudang(kode: 'GD-BDG', nama: 'Gudang Bandung', kota: 'Bandung'),
        kotaTujuan: 'Semarang',
        barang: Barang(kode: 'B-1024', nama: 'Sepatu Lari Pria', hargaSatuan: 450000),
        jumlah: 5,
        tanggalKirim: DateTime(2026, 12, 1),
        status: 'Diterima',
        latTerima: -6.9175,
        lonTerima: 107.6191,
        ketelitianTerima: 14.5,
        waktuTerima: waktu,
      )..fotoBuktiBytes = Uint8List.fromList([137, 80, 78, 71]);

      final salinan = Pengiriman.fromMap(p.toMap());
      expect(salinan.status, 'Diterima');
      expect(salinan.latTerima, -6.9175);
      expect(salinan.lonTerima, 107.6191);
      expect(salinan.ketelitianTerima, 14.5);
      expect(salinan.waktuTerima, waktu);
      expect(salinan.fotoBuktiBytes, Uint8List.fromList([137, 80, 78, 71]));
    });

    test('PengirimanRepository menyimpan & memuat ulang koordinat dan foto', () async {
      SharedPreferences.setMockInitialValues({});
      final db = await newDatabaseFactoryMemory().openDatabase('test_kirim.db');
      addTearDown(() => db.close());

      final repo = PengirimanRepository.untukPengujian(db);
      final awal = [
        Pengiriman(
          resi: 'SLG-2026-0001',
          asal: Gudang(kode: 'GD-BDG', nama: 'Gudang Bandung', kota: 'Bandung'),
          kotaTujuan: 'Surabaya',
          barang: Barang(kode: 'B-1024', nama: 'Sepatu Lari Pria', hargaSatuan: 450000),
          jumlah: 2,
          tanggalKirim: DateTime(2026, 12, 1),
          status: 'Dalam Perjalanan',
        ),
      ];

      final termuat = await repo.muatAtauInisialisasi(awal);
      expect(termuat.length, 1);

      termuat.first.ubahStatus('Diterima');
      termuat.first.latTerima = -6.8842;
      termuat.first.lonTerima = 107.5731;
      termuat.first.ketelitianTerima = 12;
      termuat.first.waktuTerima = DateTime(2026, 12, 2, 10, 0);
      await repo.simpan(termuat.first);

      final setelahSimpan = await repo.ambilSemua();
      expect(setelahSimpan.first.status, 'Diterima');
      expect(setelahSimpan.first.latTerima, -6.8842);
      expect(setelahSimpan.first.ketelitianTerima, 12);
    });
  });

  group('Pengujian Integrasi Pindai Kode ke Stok (Modul 10 Tugas 1)', () {
    test('Kode B-1024 menambah +1 unit di gudang aktif & kode asing diabaikan', () async {
      SharedPreferences.setMockInitialValues({});
      final db = await newDatabaseFactoryMemory().openDatabase('test_scan_stok.db');
      addTearDown(() => db.close());

      final repo = StokRepository.untukPengujian(db);
      final pref = Preferensi();
      await repo.pastikanContohB1024(preferensi: pref);

      final sebelum = await repo.ambilSemua(kodeGudang: 'GD-BDG');
      expect(sebelum.any((s) => s.kodeBarang == 'B-1024' && s.jumlah == 10), isTrue);

      final ringkasan = await repo.prosesHasilPindai(
        [
          'B-1024;Sepatu Lari Pria',
          'B-1024;Duplikat Sesi',
          'X-9999;Barang Asing',
        ],
        kodeGudang: 'GD-BDG',
      );

      expect(ringkasan.berhasil.length, 1);
      expect(ringkasan.berhasil.first.kodeBarang, 'B-1024');
      expect(ringkasan.berhasil.first.jumlah, 11);
      expect(ringkasan.tidakDikenal, ['X-9999']);

      final sesudah = await repo.ambilSemua(kodeGudang: 'GD-BDG');
      expect(sesudah.length, 1);
      expect(sesudah.first.jumlah, 11);
    });
  });

  group('Pengujian Widget Modul 10', () {
    testWidgets('DetailPengirimanPage menampilkan opsi saat lokasi gagal',
        (tester) async {
      final p = Pengiriman(
        resi: 'SLG-2026-0001',
        asal: Gudang(kode: 'GD-BDG', nama: 'Gudang Bandung', kota: 'Bandung'),
        kotaTujuan: 'Surabaya',
        barang: Barang(kode: 'B-1024', nama: 'Sepatu Lari Pria', hargaSatuan: 450000),
        jumlah: 10,
        tanggalKirim: DateTime(2026, 9, 8),
        status: 'Dalam Perjalanan',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DetailPengirimanPage(
            pengiriman: p,
            layananLokasi: _LokasiGagalPalsu(),
          ),
        ),
      );

      expect(find.text('Tandai Diterima'), findsOneWidget);
      expect(find.text('Ambil Foto Bukti'), findsOneWidget);

      await tester.tap(find.text('Tandai Diterima'));
      await tester.pumpAndSettle();

      expect(find.text('Gagal Membaca Lokasi'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.text('Simpan tanpa koordinat'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);

      await tester.tap(find.text('Simpan tanpa koordinat'));
      await tester.pumpAndSettle();

      expect(p.status, 'Diterima');
      expect(p.latTerima, isNull);
      expect(find.text('Disimpan tanpa koordinat'), findsOneWidget);
    });

    testWidgets('PetaArmadaPage menampilkan marker serah terima dan detail saat diketuk',
        (tester) async {
      final p = Pengiriman(
        resi: 'SLG-2026-0003',
        asal: Gudang(kode: 'GD-BDG', nama: 'Gudang Bandung', kota: 'Bandung'),
        kotaTujuan: 'Medan',
        barang: Barang(kode: 'B-3072', nama: 'Tas Ransel', hargaSatuan: 275000),
        jumlah: 35,
        tanggalKirim: DateTime(2026, 9, 10),
        status: 'Diterima',
        latTerima: -6.8900,
        lonTerima: 107.5800,
        ketelitianTerima: 18,
        waktuTerima: DateTime(2026, 12, 2, 8, 30),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PetaArmadaPage(daftarPengiriman: [p]),
        ),
      );
      await tester.pump();

      expect(find.text('Posisi Armada'), findsOneWidget);
      expect(find.text('Baca Posisi Saya'), findsOneWidget);
      expect(find.byIcon(Icons.where_to_vote), findsOneWidget);

      await tester.tap(find.byIcon(Icons.where_to_vote));
      await tester.pumpAndSettle();

      expect(find.text('Titik Serah Terima SLG-2026-0003'), findsOneWidget);
      expect(find.textContaining('18 meter'), findsOneWidget);
    });
  });
}
