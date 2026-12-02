import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';
import '../model/pengiriman.dart';
import 'preferensi.dart';

class PengirimanRepository {
  static final PengirimanRepository instance = PengirimanRepository._();
  PengirimanRepository._();

  PengirimanRepository.untukPengujian(Database db) : _db = db;

  Database? _db;
  final _store = stringMapStoreFactory.store('pengiriman');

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

  Future<List<Pengiriman>> muatAtauInisialisasi(
    List<Pengiriman> dataAwal, {
    Preferensi? preferensi,
  }) async {
    final db = await _database;
    final pref = preferensi ?? Preferensi();
    final rekamanAwal = await _store.find(db);

    if (rekamanAwal.isEmpty && !await pref.sudahSeedPengiriman()) {
      await db.transaction((txn) async {
        for (final p in dataAwal) {
          await _store.record(p.resi).put(txn, p.toMap());
        }
      });
      await pref.setSudahSeedPengiriman(true);
    }

    return ambilSemua();
  }

  Future<List<Pengiriman>> ambilSemua() async {
    final db = await _database;
    final rekaman = await _store.find(db);
    return rekaman.map((r) => Pengiriman.fromMap(r.value)).toList();
  }

  Future<void> simpan(Pengiriman pengiriman) async {
    final db = await _database;
    await _store.record(pengiriman.resi).put(db, pengiriman.toMap());
  }

  Future<void> hapus(String resi) async {
    final db = await _database;
    await _store.record(resi).delete(db);
  }
}
