import 'package:shared_preferences/shared_preferences.dart';

class Preferensi {
  static const _kGudang = 'gudang_terakhir';
  static const _kPetugas = 'nama_petugas';
  static const _kModeGelap = 'mode_gelap';
  static const _kSeedB1024 = 'seed_b1024_modul10';
  static const _kSeedPengiriman = 'seed_pengiriman_modul10';

  Future<void> simpanGudangTerakhir(String kodeGudang) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kGudang, kodeGudang);
  }

  Future<String> ambilGudangTerakhir() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kGudang) ?? 'GD-BDG';
  }

  Future<void> simpanPetugas(String nama) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kPetugas, nama);
  }

  Future<String?> ambilPetugas() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kPetugas);
  }

  Future<void> setModeGelap(bool aktif) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kModeGelap, aktif);
  }

  Future<bool> modeGelap() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kModeGelap) ?? false;
  }

  Future<bool> sudahSeedB1024() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kSeedB1024) ?? false;
  }

  Future<void> setSudahSeedB1024(bool nilai) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kSeedB1024, nilai);
  }

  Future<bool> sudahSeedPengiriman() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kSeedPengiriman) ?? false;
  }

  Future<void> setSudahSeedPengiriman(bool nilai) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kSeedPengiriman, nilai);
  }

  Future<void> bersihkan() async {
    final sp = await SharedPreferences.getInstance();
    await sp.clear();
  }
}

