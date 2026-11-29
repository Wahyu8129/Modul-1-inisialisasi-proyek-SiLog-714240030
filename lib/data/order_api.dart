import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../model/order.dart';
import 'order_cache.dart';

class GagalApi implements Exception {
  final String pesan;
  final int? kode;

  GagalApi(this.pesan, {this.kode});

  @override
  String toString() => pesan;
}

class HasilAmbilOrder {
  final List<Order> daftar;
  final bool dariCache;
  final String? pesanCache;

  HasilAmbilOrder({
    required this.daftar,
    this.dariCache = false,
    this.pesanCache,
  });
}

class OrderApi {
  static const _basis = 'https://jsonplaceholder.typicode.com';
  static const _batasWaktu = Duration(seconds: 12);

  final http.Client _client;
  final OrderCache _cache;

  OrderApi({http.Client? client, OrderCache? cache})
      : _client = client ?? http.Client(),
        _cache = cache ?? OrderCache.instance;

  // 1. GET: Mengambil daftar order dari REST API
  Future<List<Order>> ambilDaftar({int limit = 10}) async {
    final url = Uri.parse('$_basis/posts?_limit=$limit');
    try {
      final res = await _client.get(url).timeout(_batasWaktu);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List<dynamic>;
        return data
            .map((e) => Order.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (res.statusCode == 404) {
        throw GagalApi('Data order tidak ditemukan (404)', kode: 404);
      } else if (res.statusCode >= 500) {
        throw GagalApi(
          'Server sedang bermasalah, coba beberapa saat lagi',
          kode: res.statusCode,
        );
      } else {
        throw GagalApi('Permintaan ditolak server', kode: res.statusCode);
      }
    } on SocketException {
      throw GagalApi('Tidak ada koneksi internet');
    } on TimeoutException {
      throw GagalApi('Waktu tunggu habis, periksa jaringan Anda');
    } on FormatException {
      throw GagalApi('Format data dari server tidak sesuai');
    }
  }

  // 2. POST: Mengirim order baru ke server
  Future<Order> kirimOrder(Order order) async {
    final url = Uri.parse('$_basis/posts');
    try {
      final res = await _client
          .post(
            url,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(order.toJson()),
          )
          .timeout(_batasWaktu);

      if (res.statusCode == 201 || res.statusCode == 200) {
        return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      }
      throw GagalApi('Gagal mengirim order', kode: res.statusCode);
    } on SocketException {
      throw GagalApi('Tidak ada koneksi internet');
    } on TimeoutException {
      throw GagalApi('Waktu tunggu habis saat mengirim order');
    } on FormatException {
      throw GagalApi('Format balasan server tidak sesuai');
    }
  }

  // 3. PUT (Tugas Praktikum 2): Memperbarui order berdasarkan ID
  Future<Order> perbaruiOrder(Order order) async {
    if (order.id == null) {
      throw GagalApi('ID Order tidak valid untuk pembaruan');
    }
    final url = Uri.parse('$_basis/posts/${order.id}');
    try {
      final res = await _client
          .put(
            url,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(order.toJson()),
          )
          .timeout(_batasWaktu);

      if (res.statusCode == 200) {
        return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      } else if (res.statusCode == 404) {
        throw GagalApi('Order dengan ID ${order.id} tidak ditemukan', kode: 404);
      }
      throw GagalApi('Gagal memperbarui order', kode: res.statusCode);
    } on SocketException {
      throw GagalApi('Tidak ada koneksi internet');
    } on TimeoutException {
      throw GagalApi('Waktu tunggu habis saat memperbarui order');
    } on FormatException {
      throw GagalApi('Format balasan server tidak sesuai');
    }
  }

  // 4. DELETE (Tugas Praktikum 2): Menghapus order berdasarkan ID
  Future<bool> hapusOrder(int id) async {
    final url = Uri.parse('$_basis/posts/$id');
    try {
      final res = await _client.delete(url).timeout(_batasWaktu);

      if (res.statusCode == 200 || res.statusCode == 204) {
        return true;
      } else if (res.statusCode == 404) {
        throw GagalApi('Order tidak ditemukan untuk dihapus', kode: 404);
      }
      throw GagalApi('Gagal menghapus order', kode: res.statusCode);
    } on SocketException {
      throw GagalApi('Tidak ada koneksi internet');
    } on TimeoutException {
      throw GagalApi('Waktu tunggu habis saat menghapus order');
    }
  }

  // Langkah F: Pola pengambilan data dengan cadangan lokal Sembast
  Future<HasilAmbilOrder> ambilDenganCadangan({int limit = 10}) async {
    try {
      final daring = await ambilDaftar(limit: limit);
      await _cache.simpanSemua(daring);
      return HasilAmbilOrder(daftar: daring, dariCache: false);
    } on GagalApi catch (e) {
      final lokal = await _cache.ambilSemua();
      if (lokal.isEmpty) rethrow;
      return HasilAmbilOrder(
        daftar: lokal,
        dariCache: true,
        pesanCache: 'Menampilkan data tersimpan secara lokal. ($e)',
      );
    }
  }

  void tutup() => _client.close();
}
