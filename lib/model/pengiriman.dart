// ignore_for_file: prefer_initializing_formals
import 'dart:convert';
import 'dart:typed_data';
import 'barang.dart';
import 'gudang.dart';
import 'pelanggan.dart';

class Pengiriman {
  final String resi;
  final Gudang asal;
  final String kotaTujuan;
  final Barang barang;
  final int jumlah;
  final DateTime tanggalKirim;
  final Pelanggan? pelanggan;
  String _status;

  // Modul 10 (Tugas 2 & 3): Koordinat serah terima dan foto bukti
  double? latTerima;
  double? lonTerima;
  double? ketelitianTerima;
  DateTime? waktuTerima;
  String? fotoBuktiBase64;

  Pengiriman({
    required this.resi,
    required this.asal,
    required this.kotaTujuan,
    required this.barang,
    required this.jumlah,
    required this.tanggalKirim,
    this.pelanggan,
    String status = 'Draft',
    this.latTerima,
    this.lonTerima,
    this.ketelitianTerima,
    this.waktuTerima,
    this.fotoBuktiBase64,
  }) : _status = status;

  /// Konstruktor bernama untuk pengiriman yang baru didaftarkan hari ini.
  Pengiriman.baru({
    required this.resi,
    required this.asal,
    required this.kotaTujuan,
    required this.barang,
    required this.jumlah,
    this.pelanggan,
  })  : tanggalKirim = DateTime.now(),
        _status = 'Menunggu Pickup';

  String get status => _status;

  double get nilaiBarang => barang.nilaiTotal(jumlah);

  Uint8List? get fotoBuktiBytes =>
      fotoBuktiBase64 == null ? null : base64Decode(fotoBuktiBase64!);

  set fotoBuktiBytes(Uint8List? bytes) {
    fotoBuktiBase64 = bytes == null ? null : base64Encode(bytes);
  }

  static const List<String> urutanStatus = [
    'Draft',
    'Menunggu Pickup',
    'Dalam Perjalanan',
    'Tiba di Kota Tujuan',
    'Diterima',
  ];

  void ubahStatus(String statusBaru) {
    if (!urutanStatus.contains(statusBaru)) {
      throw ArgumentError('Status $statusBaru tidak dikenal');
    }

    if (urutanStatus.indexOf(statusBaru) < urutanStatus.indexOf(_status)) {
      throw StateError('Status tidak dapat mundur dari $_status ke $statusBaru');
    }

    _status = statusBaru;
  }

  Map<String, Object?> toMap() => {
        'resi': resi,
        'asal': {
          'kode': asal.kode,
          'nama': asal.nama,
          'kota': asal.kota,
          'kapasitas': asal.kapasitas,
        },
        'kotaTujuan': kotaTujuan,
        'barang': {
          'kode': barang.kode,
          'nama': barang.nama,
          'satuan': barang.satuan,
          'hargaSatuan': barang.hargaSatuan,
          'beratKg': barang.beratKg,
        },
        'jumlah': jumlah,
        'tanggalKirim': tanggalKirim.toIso8601String(),
        if (pelanggan != null)
          'pelanggan': {
            'kode': pelanggan!.kode,
            'nama': pelanggan!.nama,
            'nomorTelepon': pelanggan!.nomorTelepon,
            'alamat': pelanggan!.alamat,
          },
        'status': _status,
        if (latTerima != null) 'latTerima': latTerima,
        if (lonTerima != null) 'lonTerima': lonTerima,
        if (ketelitianTerima != null) 'ketelitianTerima': ketelitianTerima,
        if (waktuTerima != null) 'waktuTerima': waktuTerima!.toIso8601String(),
        if (fotoBuktiBase64 != null) 'fotoBuktiBase64': fotoBuktiBase64,
      };

  /// Membaca map pengiriman secara kompatibel ke belakang (data lama tanpa
  /// koordinat atau foto bukti tetap dapat dibuka).
  factory Pengiriman.fromMap(Map<String, Object?> map) {
    final asalMap = Map<String, Object?>.from(map['asal'] as Map);
    final barangMap = Map<String, Object?>.from(map['barang'] as Map);
    final pelangganRaw = map['pelanggan'] as Map?;

    return Pengiriman(
      resi: map['resi'] as String,
      asal: Gudang(
        kode: asalMap['kode'] as String,
        nama: asalMap['nama'] as String,
        kota: asalMap['kota'] as String,
        kapasitas: (asalMap['kapasitas'] as num?)?.toInt() ?? 1000,
      ),
      kotaTujuan: map['kotaTujuan'] as String,
      barang: Barang(
        kode: barangMap['kode'] as String,
        nama: barangMap['nama'] as String,
        satuan: (barangMap['satuan'] as String?) ?? 'pcs',
        hargaSatuan: (barangMap['hargaSatuan'] as num).toDouble(),
        beratKg: (barangMap['beratKg'] as num?)?.toDouble() ?? 0,
      ),
      jumlah: (map['jumlah'] as num).toInt(),
      tanggalKirim: DateTime.parse(map['tanggalKirim'] as String),
      pelanggan: pelangganRaw == null
          ? null
          : Pelanggan(
              kode: pelangganRaw['kode'] as String,
              nama: pelangganRaw['nama'] as String,
              nomorTelepon: pelangganRaw['nomorTelepon'] as String,
              alamat: pelangganRaw['alamat'] as String,
            ),
      status: (map['status'] as String?) ?? 'Draft',
      latTerima: (map['latTerima'] as num?)?.toDouble(),
      lonTerima: (map['lonTerima'] as num?)?.toDouble(),
      ketelitianTerima: (map['ketelitianTerima'] as num?)?.toDouble(),
      waktuTerima: map['waktuTerima'] != null
          ? DateTime.parse(map['waktuTerima'] as String)
          : null,
      fotoBuktiBase64: map['fotoBuktiBase64'] as String?,
    );
  }

  @override
  String toString() {
    final infoPelanggan = pelanggan != null ? ' | Kepada: ${pelanggan!.nama}' : '';
    return '$resi | ${barang.nama} x$jumlah | ${asal.kota} -> $kotaTujuan$infoPelanggan | $_status';
  }
}
