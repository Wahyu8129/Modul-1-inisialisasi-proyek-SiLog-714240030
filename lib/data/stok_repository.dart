import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';
import '../model/stok.dart';
import 'preferensi.dart';

class HasilIntegrasiPindai {
  final String kodeGudang;
  final List<Stok> berhasil;
  final List<String> tidakDikenal;

  HasilIntegrasiPindai({
    required this.kodeGudang,
    required this.berhasil,
    required this.tidakDikenal,
  });
}

class StokRepository {
  static final StokRepository instance = StokRepository._();
  StokRepository._();

  StokRepository.untukPengujian(Database db) : _db = db;

  Database? _db;
  final _store = intMapStoreFactory.store('stok');

  Future<Database> get _database async {
    if (_db != null) return _db!;
    if (kIsWeb) {
      _db = await databaseFactoryWeb.openDatabase('silog.db');
    } else {
      final dir = await getApplicationDocumentsDirectory();
      _db = await databaseFactoryIo.openDatabase('${dir.path}/silog.db');
    }
    return _db!;
  }

  /// CREATE
  Future<int> simpan(Stok stok) async {
    final db = await _database;
    return _store.add(db, stok.toMap());
  }

  /// READ seluruh data, diurutkan berdasarkan nama barang.
  /// Tugas Praktikum 2: Mendukung pencarian namaBarang dengan Filter.matchesRegExp
  Future<List<Stok>> ambilSemua({String? kodeGudang, String? kataKunci}) async {
    final db = await _database;
    final List<Filter> daftarFilter = [];

    if (kodeGudang != null && kodeGudang.isNotEmpty) {
      daftarFilter.add(Filter.equals('kodeGudang', kodeGudang));
    }

    if (kataKunci != null && kataKunci.trim().isNotEmpty) {
      daftarFilter.add(Filter.matchesRegExp(
        'namaBarang',
        RegExp(RegExp.escape(kataKunci.trim()), caseSensitive: false),
      ));
    }

    final Filter? filterAkhir = daftarFilter.isEmpty
        ? null
        : (daftarFilter.length == 1
            ? daftarFilter.first
            : Filter.and(daftarFilter));

    final finder = Finder(
      filter: filterAkhir,
      sortOrders: [SortOrder('namaBarang')],
    );

    final rekaman = await _store.find(db, finder: finder);
    return rekaman.map((r) => Stok.fromMap(r.key, r.value)).toList();
  }

  /// READ pencarian khusus (Tugas Praktikum 2)
  Future<List<Stok>> cariNamaBarang(String kataKunci, {String? kodeGudang}) async {
    return ambilSemua(kodeGudang: kodeGudang, kataKunci: kataKunci);
  }

  /// READ satu data
  Future<Stok?> ambilSatu(int id) async {
    final db = await _database;
    final nilai = await _store.record(id).get(db);
    return nilai == null ? null : Stok.fromMap(id, nilai);
  }

  /// UPDATE
  Future<void> perbarui(Stok stok) async {
    if (stok.id == null) {
      throw ArgumentError('Data tanpa id tidak dapat diperbarui');
    }
    final db = await _database;
    await _store.record(stok.id!).update(db, stok.toMap());
  }

  /// DELETE
  Future<void> hapus(int id) async {
    final db = await _database;
    await _store.record(id).delete(db);
  }

  Future<int> totalStokGudang(String kodeGudang) async {
    final daftar = await ambilSemua(kodeGudang: kodeGudang);
    return daftar.fold<int>(0, (a, s) => a + s.jumlah);
  }

  Future<void> kosongkan() async {
    final db = await _database;
    await _store.delete(db);
  }

  /// Memastikan barang contoh B-1024 tersedia di GD-BDG untuk pengujian Modul 10.
  Future<void> pastikanContohB1024({Preferensi? preferensi}) async {
    final pref = preferensi ?? Preferensi();
    if (await pref.sudahSeedB1024()) return;

    final daftar = await ambilSemua(kodeGudang: 'GD-BDG');
    final sudahAda = daftar.any((s) => s.kodeBarang.toUpperCase() == 'B-1024');
    if (!sudahAda) {
      await simpan(Stok(
        kodeBarang: 'B-1024',
        namaBarang: 'Sepatu Lari Pria',
        kodeGudang: 'GD-BDG',
        jumlah: 10,
        diperbaruiPada: DateTime.now(),
      ));
    }
    await pref.setSudahSeedB1024(true);
  }

  /// Mengurai kode hasil pemindaian dan menambah +1 unit pada gudang aktif.
  /// Kode tidak terdaftar dicatat sebagai tidak dikenal dan tidak dibuat otomatis.
  Future<HasilIntegrasiPindai> prosesHasilPindai(
    List<String> hasilPindai, {
    required String kodeGudang,
  }) async {
    final daftarGudang = await ambilSemua(kodeGudang: kodeGudang);
    final mapKode = <String, Stok>{
      for (final s in daftarGudang) s.kodeBarang.toUpperCase(): s,
    };

    final sudahDiproses = <String>{};
    final berhasil = <Stok>[];
    final tidakDikenal = <String>[];

    for (final nilai in hasilPindai) {
      final bagian = nilai.split(';');
      final kodeBarang = bagian.first.trim();
      final kunci = kodeBarang.toUpperCase();
      if (kunci.isEmpty || sudahDiproses.contains(kunci)) continue;
      sudahDiproses.add(kunci);

      final stok = mapKode[kunci];
      if (stok == null) {
        tidakDikenal.add(kodeBarang);
        continue;
      }

      final diperbarui = stok.salinDengan(jumlah: stok.jumlah + 1);
      await perbarui(diperbarui);
      mapKode[kunci] = diperbarui;
      berhasil.add(diperbarui);
    }

    return HasilIntegrasiPindai(
      kodeGudang: kodeGudang,
      berhasil: berhasil,
      tidakDikenal: tidakDikenal,
    );
  }
}
